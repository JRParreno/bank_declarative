from flask import Blueprint, jsonify, request
from flask_cors import cross_origin
from flask_restx import Namespace, Resource, fields
from app.api.v1.forms_service import FormsService

forms_bp = Blueprint('forms', __name__)
forms_ns = Namespace('forms', description='Form operations - Get form configurations for application steps. Forms are automatically generated based on step IDs.')
forms_service = FormsService()

# Swagger models
validation_rule_model = forms_ns.model('ValidationRule', {
    'rule_type': fields.String(required=True, description='Validation rule type (required, min_length, max_length, min_value, max_value, email, regex, age)'),
    'value': fields.Raw(description='Value for the validation rule (e.g., min_length=2)'),
    'error_message': fields.String(description='Error message to display if validation fails'),
    'pattern': fields.String(description='Regex pattern for regex validation'),
})

field_dependency_model = forms_ns.model('FieldDependency', {
    'field_id': fields.String(required=True, description='ID of the field this field depends on'),
    'required': fields.Boolean(description='Whether the dependency is required'),
    'action': fields.String(description='Action when dependency changes (e.g., reset_on_change)'),
})

lov_dependency_model = forms_ns.model('LOVDependency', {
    'field_id': fields.String(required=True, description='ID of the field this LOV depends on'),
    'param_name': fields.String(required=True, description='Query parameter name to send to LOV endpoint'),
    'required': fields.Boolean(description='Whether the dependency is required'),
})

lov_config_model = forms_ns.model('LOVConfig', {
    'lov_type': fields.String(required=True, description='LOV type: static (loaded once) or dynamic (reloaded on dependency change)'),
    'endpoint': fields.String(required=True, description='API endpoint to fetch LOV data (e.g., /api/v1/lov/cities)'),
    'value_field': fields.String(required=True, description='Field name in response to use as value'),
    'label_field': fields.String(required=True, description='Field name in response to use as display label'),
    'dependencies': fields.List(fields.Nested(lov_dependency_model), description='List of field dependencies for dynamic LOVs'),
})

ui_config_model = forms_ns.model('UIConfig', {
    'autocomplete': fields.String(description='HTML autocomplete attribute'),
    'text_input_type': fields.String(description='Text input type (text, emailAddress, phone, etc.)'),
    'capitalization': fields.String(description='Text capitalization (words, sentences, none)'),
    'date_format': fields.String(description='Date format (e.g., dd/MM/yyyy)'),
    'first_date': fields.String(description='First selectable date'),
    'last_date': fields.String(description='Last selectable date (can be "today")'),
    'prefix': fields.String(description='Prefix for number fields (e.g., ₱, $)'),
    'suffix': fields.String(description='Suffix for number fields'),
    'decimal_places': fields.Integer(description='Number of decimal places for number fields'),
    'thousand_separator': fields.Boolean(description='Whether to show thousand separator'),
    'min_lines': fields.Integer(description='Minimum lines for textarea'),
    'max_lines': fields.Integer(description='Maximum lines for textarea'),
    'allowed_types': fields.List(fields.String, description='Allowed file types for file upload'),
    'max_size_mb': fields.Integer(description='Maximum file size in MB for file upload'),
    'multiple': fields.Boolean(description='Whether multiple files allowed'),
    'layout': fields.String(description='Layout for radio buttons (horizontal, vertical)'),
    'lov_config': fields.Nested(lov_config_model, description='LOV configuration for dropdown/radio fields'),
    'show_terms_link': fields.Boolean(description='Whether to show terms link'),
    'terms_url': fields.String(description='URL for terms and conditions'),
})

field_model = forms_ns.model('Field', {
    'field_id': fields.String(required=True, description='Unique field identifier'),
    'field_type': fields.String(required=True, description='Field type: text, email, phone, number, date, dropdown, radio, checkbox, textarea, file_upload'),
    'label': fields.String(required=True, description='Field label displayed to user'),
    'placeholder': fields.String(description='Placeholder text'),
    'is_required': fields.Boolean(required=True, description='Whether field is required'),
    'validation_rules': fields.List(fields.Nested(validation_rule_model), description='Validation rules for this field'),
    'ui_config': fields.Nested(ui_config_model, description='UI configuration for this field'),
    'dependencies': fields.List(fields.Nested(field_dependency_model), description='Field dependencies (for cascading fields)'),
})

form_model = forms_ns.model('Form', {
    'form_id': fields.String(required=True, description='Unique form identifier'),
    'form_title': fields.String(required=True, description='Form title'),
    'form_description': fields.String(description='Form description'),
    'fields': fields.List(fields.Nested(field_model), description='List of fields in the form'),
})

form_response_model = forms_ns.model('FormResponse', {
    'success': fields.Boolean(required=True),
    'data': fields.Nested(form_model),
})


# Swagger/RESTX endpoints
@forms_ns.route('/<form_id>')
@forms_ns.param('form_id', 'Form ID (e.g., basic_details_form, personal_info_form, or {step_id}_form)')
class FormConfiguration(Resource):
    @forms_ns.doc(
        'get_form_configuration',
        description='''
        Get form configuration by form_id.
        
        **How to get form_id:**
        1. Get product configuration: GET /api/v1/products/{product_id}/configuration
        2. Check the "steps" array - each step that has a form will have a "form_id" field
        3. Use that form_id to get the form configuration
        
        **Form ID Format:**
        - Forms are automatically generated based on step_id
        - Format: {step_id}_form (e.g., basic_details -> basic_details_form)
        - Manual forms can override auto-generated forms
        
        **Supported step_ids (auto-generated forms):**
        - terms_conditions: Terms and conditions acceptance
        - basic_details: Basic information (name, DOB, phone, email)
        - personal_info: Comprehensive personal information
        - employment_info: Employment details
        - additional_info: Additional information/notes
        - ekyc: eKYC verification with ID upload
        - upload_documents: Document upload form
        - loan_calculator: Loan calculator form
        '''
    )
    @forms_ns.marshal_with(form_response_model)
    def get(self, form_id):
        """Get form configuration by form ID"""
        try:
            form_config = forms_service.get_form_configuration(form_id)
            
            if form_config:
                return {
                    'success': True,
                    'data': form_config
                }, 200
            else:
                forms_ns.abort(404, f'Form "{form_id}" not found')
        except Exception as e:
            forms_ns.abort(500, str(e))


@forms_ns.route('/step/<step_id>')
@forms_ns.param('step_id', 'Step ID (e.g., basic_details, personal_info, terms_conditions)')
class FormByStep(Resource):
    @forms_ns.doc(
        'get_form_by_step',
        description='''
        Get form configuration by step_id.
        
        This endpoint automatically generates forms for steps that don't have manually defined forms.
        It's the recommended way to get forms as it doesn't require knowing the form_id.
        
        **How to get step_id:**
        1. Get product configuration: GET /api/v1/products/{product_id}/configuration
        2. Check the "steps" array - each step has a "step_id" field
        3. Use that step_id to get the form configuration
        
        **Supported step_ids:**
        - terms_conditions: Terms and conditions acceptance checkbox
        - basic_details: Basic information entry form
        - personal_info: Comprehensive personal information form
        - employment_info: Employment information form
        - additional_info: Additional information form
        - ekyc: eKYC verification form
        - upload_documents: Document upload form
        - loan_calculator: Loan calculator form
        
        **Steps without forms:**
        - product_selection: No form (product already selected)
        - review: No form (review step)
        - status: No form (status display)
        '''
    )
    @forms_ns.marshal_with(form_response_model)
    def get(self, step_id):
        """Get form configuration by step ID"""
        try:
            form_config = forms_service.get_form_by_step(step_id)
            
            if form_config:
                return {
                    'success': True,
                    'data': form_config
                }, 200
            else:
                forms_ns.abort(404, f'Form not found for step "{step_id}". This step may not require a form.')
        except Exception as e:
            forms_ns.abort(500, str(e))


# Legacy blueprint endpoints (for backward compatibility)
@forms_bp.route('/<form_id>', methods=['GET', 'OPTIONS'])
@cross_origin()
def get_form_configuration(form_id):
    """Get form configuration by ID"""
    if request.method == 'OPTIONS':
        return jsonify({}), 200
    
    try:
        form_config = forms_service.get_form_configuration(form_id)
        
        if form_config:
            return jsonify({
                'success': True,
                'data': form_config
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': 'Form not found'
            }), 404
    except Exception as e:
        return jsonify({
            'success': False,
            'message': str(e)
        }), 500


@forms_bp.route('/step/<step_id>', methods=['GET', 'OPTIONS'])
@cross_origin()
def get_form_by_step(step_id):
    """Get form configuration by step ID"""
    if request.method == 'OPTIONS':
        return jsonify({}), 200
    
    try:
        form_config = forms_service.get_form_by_step(step_id)
        
        if form_config:
            return jsonify({
                'success': True,
                'data': form_config
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': 'Form not found for this step'
            }), 404
    except Exception as e:
        return jsonify({
            'success': False,
            'message': str(e)
        }), 500


