"""Forms Service - Business logic for form configurations"""
from app.api.v1.form_generator import FormGenerator
from app.api.v1.products_service import ProductsService


class FormsService:
    """Service for managing form configurations"""
    
    # Mock form configurations
    FORMS = {
        'personal_info_form': {
            'form_id': 'personal_info_form',
            'form_title': 'Personal Information',
            'form_description': 'Please provide your personal details',
            'fields': [
                {
                    'field_id': 'first_name',
                    'field_type': 'text',
                    'label': 'First Name',
                    'placeholder': 'Enter your first name',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'First name is required'
                        },
                        {
                            'rule_type': 'min_length',
                            'value': 2,
                            'error_message': 'First name must be at least 2 characters'
                        },
                        {
                            'rule_type': 'max_length',
                            'value': 50,
                            'error_message': 'First name cannot exceed 50 characters'
                        },
                        {
                            'rule_type': 'regex',
                            'pattern': r'^[a-zA-Z\s]+$',
                            'error_message': 'First name can only contain letters'
                        }
                    ],
                    'ui_config': {
                        'autocomplete': 'given-name',
                        'text_input_type': 'text',
                        'capitalization': 'words'
                    }
                },
                {
                    'field_id': 'last_name',
                    'field_type': 'text',
                    'label': 'Last Name',
                    'placeholder': 'Enter your last name',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Last name is required'
                        },
                        {
                            'rule_type': 'min_length',
                            'value': 2,
                            'error_message': 'Last name must be at least 2 characters'
                        },
                        {
                            'rule_type': 'max_length',
                            'value': 50,
                            'error_message': 'Last name cannot exceed 50 characters'
                        }
                    ],
                    'ui_config': {
                        'autocomplete': 'family-name',
                        'text_input_type': 'text',
                        'capitalization': 'words'
                    }
                },
                {
                    'field_id': 'date_of_birth',
                    'field_type': 'date',
                    'label': 'Date of Birth',
                    'placeholder': 'Select your date of birth',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Date of birth is required'
                        },
                        {
                            'rule_type': 'age',
                            'min_age': 18,
                            'error_message': 'You must be at least 18 years old'
                        }
                    ],
                    'ui_config': {
                        'date_format': 'dd/MM/yyyy',
                        'first_date': '1900-01-01',
                        'last_date': 'today'
                    }
                },
                {
                    'field_id': 'email',
                    'field_type': 'email',
                    'label': 'Email Address',
                    'placeholder': 'Enter your email address',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Email is required'
                        },
                        {
                            'rule_type': 'email',
                            'error_message': 'Please enter a valid email address'
                        }
                    ],
                    'ui_config': {
                        'autocomplete': 'email',
                        'text_input_type': 'emailAddress'
                    }
                },
                {
                    'field_id': 'phone',
                    'field_type': 'phone',
                    'label': 'Phone Number',
                    'placeholder': 'Enter your phone number',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Phone number is required'
                        },
                        {
                            'rule_type': 'regex',
                            'pattern': r'^\+?[0-9]{10,15}$',
                            'error_message': 'Please enter a valid phone number'
                        }
                    ],
                    'ui_config': {
                        'autocomplete': 'tel',
                        'text_input_type': 'phone'
                    }
                },
                {
                    'field_id': 'marital_status',
                    'field_type': 'dropdown',
                    'label': 'Marital Status',
                    'placeholder': 'Select marital status',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Marital status is required'
                        }
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/marital-status',
                            'value_field': 'value',
                            'label_field': 'label',
                            'dependencies': None
                        }
                    }
                },
                {
                    'field_id': 'citizenship',
                    'field_type': 'dropdown',
                    'label': 'Citizenship',
                    'placeholder': 'Select citizenship',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Citizenship is required'
                        }
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/citizenship',
                            'value_field': 'value',
                            'label_field': 'label',
                            'dependencies': None
                        }
                    }
                },
                {
                    'field_id': 'gender',
                    'field_type': 'radio',
                    'label': 'Gender',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Gender is required'
                        }
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/gender',
                            'value_field': 'value',
                            'label_field': 'label',
                            'dependencies': None
                        },
                        'layout': 'horizontal'
                    }
                },
                {
                    'field_id': 'region',
                    'field_type': 'dropdown',
                    'label': 'Region',
                    'placeholder': 'Select region',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Region is required'
                        }
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/regions',
                            'value_field': 'region_code',
                            'label_field': 'region_name',
                            'dependencies': None
                        }
                    }
                },
                {
                    'field_id': 'city',
                    'field_type': 'dropdown',
                    'label': 'City',
                    'placeholder': 'Select city',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'City is required'
                        }
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'dynamic',
                            'endpoint': '/api/v1/lov/cities',
                            'value_field': 'city_code',
                            'label_field': 'city_name',
                            'dependencies': [
                                {
                                    'field_id': 'region',
                                    'param_name': 'region_code',
                                    'required': True
                                }
                            ]
                        }
                    },
                    'dependencies': [
                        {
                            'field_id': 'region',
                            'required': True,
                            'action': 'reset_on_change'
                        }
                    ]
                },
                {
                    'field_id': 'barangay',
                    'field_type': 'dropdown',
                    'label': 'Barangay',
                    'placeholder': 'Select barangay',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Barangay is required'
                        }
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'dynamic',
                            'endpoint': '/api/v1/lov/barangays',
                            'value_field': 'barangay_code',
                            'label_field': 'barangay_name',
                            'dependencies': [
                                {
                                    'field_id': 'city',
                                    'param_name': 'city_code',
                                    'required': True
                                }
                            ]
                        }
                    },
                    'dependencies': [
                        {
                            'field_id': 'city',
                            'required': True,
                            'action': 'reset_on_change'
                        }
                    ]
                },
                {
                    'field_id': 'street_address',
                    'field_type': 'textarea',
                    'label': 'Street Address',
                    'placeholder': 'Enter your street address',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Street address is required'
                        },
                        {
                            'rule_type': 'max_length',
                            'value': 200,
                            'error_message': 'Address cannot exceed 200 characters'
                        }
                    ],
                    'ui_config': {
                        'max_lines': 3,
                        'min_lines': 2
                    }
                }
            ]
        },
        'basic_details_form': {
            'form_id': 'basic_details_form',
            'form_title': 'Basic Details Entry',
            'form_description': 'Please provide your basic information',
            'fields': [
                {
                    'field_id': 'first_name',
                    'field_type': 'text',
                    'label': 'First Name',
                    'placeholder': 'Enter your first name',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'First name is required'
                        }
                    ]
                },
                {
                    'field_id': 'last_name',
                    'field_type': 'text',
                    'label': 'Last Name',
                    'placeholder': 'Enter your last name',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Last name is required'
                        }
                    ]
                },
                {
                    'field_id': 'date_of_birth',
                    'field_type': 'date',
                    'label': 'Date of Birth',
                    'placeholder': 'Select your date of birth',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Date of birth is required'
                        }
                    ]
                },
                {
                    'field_id': 'phone',
                    'field_type': 'phone',
                    'label': 'Phone Number',
                    'placeholder': 'Enter your phone number',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Phone number is required'
                        }
                    ]
                },
                {
                    'field_id': 'email',
                    'field_type': 'email',
                    'label': 'Email Address',
                    'placeholder': 'Enter your email address',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'Email is required'
                        },
                        {
                            'rule_type': 'email',
                            'error_message': 'Please enter a valid email address'
                        }
                    ]
                }
            ]
        },
        'terms_conditions_form': {
            'form_id': 'terms_conditions_form',
            'form_title': 'Terms and Conditions',
            'form_description': 'Please read and accept the terms and conditions',
            'fields': [
                {
                    'field_id': 'terms_accepted',
                    'field_type': 'checkbox',
                    'label': 'I agree to the terms and conditions',
                    'is_required': True,
                    'validation_rules': [
                        {
                            'rule_type': 'required',
                            'error_message': 'You must accept the terms and conditions'
                        }
                    ],
                    'ui_config': {
                        'show_terms_link': True,
                        'terms_url': '/terms'
                    }
                }
            ]
        }
    }
    
    # Step to Form mapping
    STEP_FORM_MAPPING = {
        'personal_info': 'personal_info_form',
        'basic_details': 'basic_details_form',
        'terms_conditions': 'terms_conditions_form',
    }
    
    def get_form_configuration(self, form_id):
        """Get form configuration by form ID"""
        # First check manually defined forms
        form = self.FORMS.get(form_id)
        if form:
            return form
        
        # Try to generate form from form_id (assuming form_id follows pattern {step_id}_form)
        if form_id.endswith('_form'):
            step_id = form_id[:-5]  # Remove '_form' suffix
            # Try to find step in any product
            products_service = ProductsService()
            for product_id, product_config in products_service.PRODUCTS.items():
                for step in product_config.get('steps', []):
                    if step.get('step_id') == step_id:
                        return FormGenerator.generate_form_for_step(
                            step_id=step_id,
                            step_name=step.get('step_name', step_id),
                            step_config=step
                        )
        
        return None
    
    def get_form_by_step(self, step_id):
        """Get form configuration by step ID - generates automatically if not manually defined"""
        # First check manual mapping
        form_id = self.STEP_FORM_MAPPING.get(step_id)
        if form_id:
            form = self.get_form_configuration(form_id)
            if form:
                return form
        
        # Generate form automatically based on step_id
        # Try to find step in any product to get step details
        products_service = ProductsService()
        for product_id, product_config in products_service.PRODUCTS.items():
            for step in product_config.get('steps', []):
                if step.get('step_id') == step_id:
                    generated_form = FormGenerator.generate_form_for_step(
                        step_id=step_id,
                        step_name=step.get('step_name', step_id),
                        step_config=step
                    )
                    if generated_form:
                        return generated_form
                    break
        
        return None
    
    def get_all_forms(self):
        """Get all form configurations"""
        return list(self.FORMS.values())


