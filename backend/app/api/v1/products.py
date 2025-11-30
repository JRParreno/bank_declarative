from flask import Blueprint, jsonify, request
from flask_cors import cross_origin
from flask_restx import Namespace, Resource, fields
from app.api.v1.products_service import ProductsService

products_bp = Blueprint('products', __name__)
products_ns = Namespace('products', description='Product operations')
products_service = ProductsService()

# Swagger models
product_model = products_ns.model('Product', {
    'product_id': fields.String(required=True, description='Product ID'),
    'product_name': fields.String(required=True, description='Product name'),
    'description': fields.String(description='Product description'),
})

step_model = products_ns.model('Step', {
    'step_id': fields.String(required=True, description='Step ID - use this with GET /api/v1/forms/step/{step_id} to get form configuration'),
    'step_name': fields.String(required=True, description='Step name'),
    'order': fields.Integer(required=True, description='Step order'),
    'is_required': fields.Boolean(description='Is step required'),
    'form_id': fields.String(description='Form ID - use this with GET /api/v1/forms/{form_id} to get form configuration. Auto-generated if not specified.'),
    'condition_field_id': fields.String(description='Condition field ID for conditional steps'),
    'condition_value': fields.String(description='Condition value for conditional steps'),
})

product_config_model = products_ns.model('ProductConfiguration', {
    'product_id': fields.String(required=True),
    'product_name': fields.String(required=True),
    'description': fields.String(),
    'steps': fields.List(fields.Nested(step_model)),
    'application_source': fields.String(),
    'source_metadata': fields.Raw(),
})

products_response_model = products_ns.model('ProductsResponse', {
    'success': fields.Boolean(required=True),
    'data': fields.List(fields.Nested(product_model)),
})

config_response_model = products_ns.model('ConfigResponse', {
    'success': fields.Boolean(required=True),
    'data': fields.Nested(product_config_model),
})


# Swagger/RESTX endpoints
@products_ns.route('/')
class ProductsList(Resource):
    @products_ns.doc('list_products')
    @products_ns.marshal_with(products_response_model)
    def get(self):
        """Get all available products"""
        try:
            products = products_service.get_all_products()
            return {
                'success': True,
                'data': products
            }, 200
        except Exception as e:
            products_ns.abort(500, str(e))


@products_ns.route('/<product_id>/configuration')
@products_ns.param('product_id', 'Product ID')
@products_ns.param('application_source', 'Application source (query parameter)', _in='query')
class ProductConfiguration(Resource):
    @products_ns.doc(
        'get_product_configuration',
        description='''
        Get product configuration including all steps.
        
        **To get form configurations:**
        1. Each step in the response has a "form_id" field (auto-generated if not specified)
        2. Use the form_id with GET /api/v1/forms/{form_id}
        3. Or use the step_id with GET /api/v1/forms/step/{step_id}
        
        **Example workflow:**
        1. GET /api/v1/products/credit_card_001/configuration
        2. Find step with step_id="basic_details"
        3. Get form: GET /api/v1/forms/step/basic_details
        4. Or use form_id if present: GET /api/v1/forms/basic_details_form
        '''
    )
    @products_ns.marshal_with(config_response_model)
    def get(self, product_id):
        """Get product configuration by ID with auto-generated form_id for each step"""
        try:
            application_source = request.args.get('application_source', 'DIGITAL')
            source_metadata = request.args.to_dict()
            source_metadata.pop('application_source', None)
            
            config = products_service.get_product_configuration(
                product_id=product_id,
                application_source=application_source,
                source_metadata=source_metadata
            )
            
            if config:
                return {
                    'success': True,
                    'data': config
                }, 200
            else:
                products_ns.abort(404, 'Product not found')
        except Exception as e:
            products_ns.abort(500, str(e))


# Legacy blueprint endpoints (for backward compatibility)
@products_bp.route('/', methods=['GET', 'OPTIONS'])
@cross_origin()
def get_products():
    """Get all available products"""
    if request.method == 'OPTIONS':
        return jsonify({}), 200
    
    try:
        products = products_service.get_all_products()
        return jsonify({
            'success': True,
            'data': products
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'message': str(e)
        }), 500


@products_bp.route('/<product_id>/configuration', methods=['GET', 'OPTIONS'])
@cross_origin()
def get_product_configuration(product_id):
    """Get product configuration by ID"""
    if request.method == 'OPTIONS':
        return jsonify({}), 200
    
    try:
        application_source = request.args.get('application_source', 'DIGITAL')
        source_metadata = request.args.to_dict()
        source_metadata.pop('application_source', None)
        
        config = products_service.get_product_configuration(
            product_id=product_id,
            application_source=application_source,
            source_metadata=source_metadata
        )
        
        if config:
            return jsonify({
                'success': True,
                'data': config
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': 'Product not found'
            }), 404
    except Exception as e:
        return jsonify({
            'success': False,
            'message': str(e)
        }), 500
