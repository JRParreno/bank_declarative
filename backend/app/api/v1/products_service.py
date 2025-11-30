"""Products Service - Business logic for products"""


class ProductsService:
    """Service for managing products and configurations"""
    
    # Mock data - In production, this would come from a database
    PRODUCTS = {
        'credit_card_001': {
            'product_id': 'credit_card_001',
            'product_name': 'Credit Card',
            'description': 'Premium Credit Card Application',
            'steps': [
                {
                    'step_id': 'product_selection',
                    'step_name': 'Product Selection',
                    'order': 1,
                    'is_required': True,
                    'condition_field_id': None,
                    'condition_value': None,
                },
                {
                    'step_id': 'terms_conditions',
                    'step_name': 'Terms and Conditions',
                    'order': 2,
                    'is_required': True,
                },
                {
                    'step_id': 'basic_details',
                    'step_name': 'Basic Details Entry',
                    'order': 3,
                    'is_required': True,
                    'form_id': 'basic_details_form',
                    'otp_validation': {
                        'enabled': True,
                        'retry_limit': 3,
                        'resend_cooldown_seconds': 180,
                        'lockout_duration_seconds': 300,
                    },
                    'dedup_check': {
                        'enabled': True,
                        'check_fields': ['first_name', 'last_name', 'dob', 'phone', 'email'],
                    },
                },
                {
                    'step_id': 'personal_info',
                    'step_name': 'Personal Information',
                    'order': 4,
                    'is_required': True,
                    'form_id': 'personal_info_form',
                },
                {
                    'step_id': 'employment_info',
                    'step_name': 'Employment Information',
                    'order': 5,
                    'is_required': True,
                },
                {
                    'step_id': 'review',
                    'step_name': 'Review Details',
                    'order': 6,
                    'is_required': True,
                },
                {
                    'step_id': 'additional_info',
                    'step_name': 'Additional Information',
                    'order': 7,
                    'is_required': True,
                },
                {
                    'step_id': 'ekyc',
                    'step_name': 'eKYC Verification',
                    'order': 8,
                    'is_required': True,
                },
                {
                    'step_id': 'upload_documents',
                    'step_name': 'Upload Income Documents',
                    'order': 9,
                    'is_required': True,
                },
                {
                    'step_id': 'status',
                    'step_name': 'Application Status',
                    'order': 10,
                    'is_required': True,
                },
            ]
        },
        'personal_loan_001': {
            'product_id': 'personal_loan_001',
            'product_name': 'Personal Loan',
            'description': 'Personal Loan Application',
            'steps': [
                {
                    'step_id': 'loan_calculator',
                    'step_name': 'Loan Calculator',
                    'order': 1,
                    'is_required': True,
                },
                {
                    'step_id': 'terms_conditions',
                    'step_name': 'Terms and Conditions',
                    'order': 2,
                    'is_required': True,
                },
                # Similar steps as credit card but without upload_documents
            ]
        },
    }
    
    def get_all_products(self):
        """Get list of all available products"""
        return list(self.PRODUCTS.values())
    
    def get_product_configuration(self, product_id, application_source='DIGITAL', source_metadata=None):
        """Get configuration for a specific product"""
        product = self.PRODUCTS.get(product_id)
        
        if not product:
            return None
        
        # Create a copy to avoid modifying original
        import copy
        config = copy.deepcopy(product)
        config['application_source'] = application_source
        config['source_metadata'] = source_metadata or {}
        
        # Auto-assign form_id to steps that need forms
        from app.api.v1.form_generator import FormGenerator
        for step in config.get('steps', []):
            step_id = step.get('step_id')
            if step_id and not step.get('form_id'):
                # Check if this step should have a form
                generated_form = FormGenerator.generate_form_for_step(
                    step_id=step_id,
                    step_name=step.get('step_name', step_id),
                    step_config=step
                )
                if generated_form:
                    step['form_id'] = generated_form['form_id']
        
        return config

