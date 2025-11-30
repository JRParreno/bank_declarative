"""Form Generator - Automatically generates forms based on step configurations"""


class FormGenerator:
    """Generates form configurations based on step IDs"""
    
    @staticmethod
    def generate_form_for_step(step_id, step_name, step_config=None):
        """
        Generate form configuration for a given step
        
        Args:
            step_id: Step ID (e.g., 'basic_details', 'personal_info')
            step_name: Step name for display
            step_config: Optional step configuration dictionary
        
        Returns:
            Form configuration dictionary or None if step doesn't need a form
        """
        step_config = step_config or {}
        
        # Skip steps that don't need forms
        if step_id in ['product_selection', 'review', 'status']:
            return None
        
        # Generate form based on step_id
        form_generators = {
            'terms_conditions': FormGenerator._generate_terms_form,
            'basic_details': FormGenerator._generate_basic_details_form,
            'personal_info': FormGenerator._generate_personal_info_form,
            'employment_info': FormGenerator._generate_employment_form,
            'additional_info': FormGenerator._generate_additional_info_form,
            'ekyc': FormGenerator._generate_ekyc_form,
            'upload_documents': FormGenerator._generate_upload_documents_form,
            'loan_calculator': FormGenerator._generate_loan_calculator_form,
        }
        
        generator = form_generators.get(step_id)
        if generator:
            return generator(step_name, step_config)
        
        # Default form for unknown steps
        return FormGenerator._generate_default_form(step_id, step_name)
    
    @staticmethod
    def _generate_terms_form(step_name, step_config):
        """Generate terms and conditions form"""
        return {
            'form_id': f'{step_config.get("form_id") or "terms_conditions_form"}',
            'form_title': step_name,
            'form_description': 'Please read and accept the terms and conditions to proceed',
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
    
    @staticmethod
    def _generate_basic_details_form(step_name, step_config):
        """Generate basic details form"""
        return {
            'form_id': f'{step_config.get("form_id") or "basic_details_form"}',
            'form_title': step_name,
            'form_description': 'Please provide your basic information',
            'fields': [
                {
                    'field_id': 'first_name',
                    'field_type': 'text',
                    'label': 'First Name',
                    'placeholder': 'Enter your first name',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'First name is required'},
                        {'rule_type': 'min_length', 'value': 2, 'error_message': 'First name must be at least 2 characters'},
                        {'rule_type': 'max_length', 'value': 50, 'error_message': 'First name cannot exceed 50 characters'}
                    ],
                    'ui_config': {'autocomplete': 'given-name', 'capitalization': 'words'}
                },
                {
                    'field_id': 'last_name',
                    'field_type': 'text',
                    'label': 'Last Name',
                    'placeholder': 'Enter your last name',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Last name is required'},
                        {'rule_type': 'min_length', 'value': 2, 'error_message': 'Last name must be at least 2 characters'}
                    ],
                    'ui_config': {'autocomplete': 'family-name', 'capitalization': 'words'}
                },
                {
                    'field_id': 'date_of_birth',
                    'field_type': 'date',
                    'label': 'Date of Birth',
                    'placeholder': 'Select your date of birth',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Date of birth is required'},
                        {'rule_type': 'age', 'min_age': 18, 'error_message': 'You must be at least 18 years old'}
                    ],
                    'ui_config': {'date_format': 'dd/MM/yyyy', 'first_date': '1900-01-01', 'last_date': 'today'}
                },
                {
                    'field_id': 'phone',
                    'field_type': 'phone',
                    'label': 'Phone Number',
                    'placeholder': 'Enter your phone number',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Phone number is required'},
                        {'rule_type': 'regex', 'pattern': r'^\+?[0-9]{10,15}$', 'error_message': 'Please enter a valid phone number'}
                    ],
                    'ui_config': {'autocomplete': 'tel'}
                },
                {
                    'field_id': 'email',
                    'field_type': 'email',
                    'label': 'Email Address',
                    'placeholder': 'Enter your email address',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Email is required'},
                        {'rule_type': 'email', 'error_message': 'Please enter a valid email address'}
                    ],
                    'ui_config': {'autocomplete': 'email'}
                }
            ]
        }
    
    @staticmethod
    def _generate_personal_info_form(step_name, step_config):
        """Generate comprehensive personal information form"""
        return {
            'form_id': f'{step_config.get("form_id") or "personal_info_form"}',
            'form_title': step_name,
            'form_description': 'Please provide your personal details',
            'fields': [
                {
                    'field_id': 'first_name',
                    'field_type': 'text',
                    'label': 'First Name',
                    'placeholder': 'Enter your first name',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'First name is required'},
                        {'rule_type': 'min_length', 'value': 2, 'error_message': 'First name must be at least 2 characters'}
                    ],
                    'ui_config': {'autocomplete': 'given-name', 'capitalization': 'words'}
                },
                {
                    'field_id': 'last_name',
                    'field_type': 'text',
                    'label': 'Last Name',
                    'placeholder': 'Enter your last name',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Last name is required'},
                        {'rule_type': 'min_length', 'value': 2, 'error_message': 'Last name must be at least 2 characters'}
                    ],
                    'ui_config': {'autocomplete': 'family-name', 'capitalization': 'words'}
                },
                {
                    'field_id': 'middle_name',
                    'field_type': 'text',
                    'label': 'Middle Name',
                    'placeholder': 'Enter your middle name (optional)',
                    'is_required': False,
                    'validation_rules': [],
                    'ui_config': {'capitalization': 'words'}
                },
                {
                    'field_id': 'date_of_birth',
                    'field_type': 'date',
                    'label': 'Date of Birth',
                    'placeholder': 'Select your date of birth',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Date of birth is required'},
                        {'rule_type': 'age', 'min_age': 18, 'error_message': 'You must be at least 18 years old'}
                    ],
                    'ui_config': {'date_format': 'dd/MM/yyyy', 'first_date': '1900-01-01', 'last_date': 'today'}
                },
                {
                    'field_id': 'gender',
                    'field_type': 'radio',
                    'label': 'Gender',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Gender is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/gender',
                            'value_field': 'value',
                            'label_field': 'label'
                        },
                        'layout': 'horizontal'
                    }
                },
                {
                    'field_id': 'marital_status',
                    'field_type': 'dropdown',
                    'label': 'Marital Status',
                    'placeholder': 'Select marital status',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Marital status is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/marital-status',
                            'value_field': 'value',
                            'label_field': 'label'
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
                        {'rule_type': 'required', 'error_message': 'Citizenship is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/citizenship',
                            'value_field': 'value',
                            'label_field': 'label'
                        }
                    }
                },
                {
                    'field_id': 'email',
                    'field_type': 'email',
                    'label': 'Email Address',
                    'placeholder': 'Enter your email address',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Email is required'},
                        {'rule_type': 'email', 'error_message': 'Please enter a valid email address'}
                    ],
                    'ui_config': {'autocomplete': 'email'}
                },
                {
                    'field_id': 'phone',
                    'field_type': 'phone',
                    'label': 'Phone Number',
                    'placeholder': 'Enter your phone number',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Phone number is required'},
                        {'rule_type': 'regex', 'pattern': r'^\+?[0-9]{10,15}$', 'error_message': 'Please enter a valid phone number'}
                    ],
                    'ui_config': {'autocomplete': 'tel'}
                },
                {
                    'field_id': 'region',
                    'field_type': 'dropdown',
                    'label': 'Region',
                    'placeholder': 'Select region',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Region is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/regions',
                            'value_field': 'region_code',
                            'label_field': 'region_name'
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
                        {'rule_type': 'required', 'error_message': 'City is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'dynamic',
                            'endpoint': '/api/v1/lov/cities',
                            'value_field': 'city_code',
                            'label_field': 'city_name',
                            'dependencies': [
                                {'field_id': 'region', 'param_name': 'region_code', 'required': True}
                            ]
                        }
                    },
                    'dependencies': [
                        {'field_id': 'region', 'required': True, 'action': 'reset_on_change'}
                    ]
                },
                {
                    'field_id': 'barangay',
                    'field_type': 'dropdown',
                    'label': 'Barangay',
                    'placeholder': 'Select barangay',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Barangay is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'dynamic',
                            'endpoint': '/api/v1/lov/barangays',
                            'value_field': 'barangay_code',
                            'label_field': 'barangay_name',
                            'dependencies': [
                                {'field_id': 'city', 'param_name': 'city_code', 'required': True}
                            ]
                        }
                    },
                    'dependencies': [
                        {'field_id': 'city', 'required': True, 'action': 'reset_on_change'}
                    ]
                },
                {
                    'field_id': 'street_address',
                    'field_type': 'textarea',
                    'label': 'Street Address',
                    'placeholder': 'Enter your street address',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Street address is required'},
                        {'rule_type': 'max_length', 'value': 200, 'error_message': 'Address cannot exceed 200 characters'}
                    ],
                    'ui_config': {'max_lines': 3, 'min_lines': 2}
                }
            ]
        }
    
    @staticmethod
    def _generate_employment_form(step_name, step_config):
        """Generate employment information form"""
        return {
            'form_id': f'{step_config.get("form_id") or "employment_info_form"}',
            'form_title': step_name,
            'form_description': 'Please provide your employment details',
            'fields': [
                {
                    'field_id': 'employment_status',
                    'field_type': 'dropdown',
                    'label': 'Employment Status',
                    'placeholder': 'Select employment status',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Employment status is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/employment-status',
                            'value_field': 'value',
                            'label_field': 'label'
                        }
                    }
                },
                {
                    'field_id': 'employment_type',
                    'field_type': 'dropdown',
                    'label': 'Employment Type',
                    'placeholder': 'Select employment type',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Employment type is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/employment-type',
                            'value_field': 'value',
                            'label_field': 'label'
                        }
                    }
                },
                {
                    'field_id': 'company_name',
                    'field_type': 'text',
                    'label': 'Company Name',
                    'placeholder': 'Enter your company name',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Company name is required'}
                    ],
                    'ui_config': {}
                },
                {
                    'field_id': 'job_title',
                    'field_type': 'text',
                    'label': 'Job Title',
                    'placeholder': 'Enter your job title',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Job title is required'}
                    ],
                    'ui_config': {}
                },
                {
                    'field_id': 'industry',
                    'field_type': 'dropdown',
                    'label': 'Industry',
                    'placeholder': 'Select industry',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Industry is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/industry',
                            'value_field': 'value',
                            'label_field': 'label'
                        }
                    }
                },
                {
                    'field_id': 'years_in_employment',
                    'field_type': 'number',
                    'label': 'Years in Current Employment',
                    'placeholder': 'Enter years',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Years in employment is required'},
                        {'rule_type': 'min_value', 'value': 0, 'error_message': 'Years cannot be negative'}
                    ],
                    'ui_config': {'decimal_places': 0}
                },
                {
                    'field_id': 'monthly_income',
                    'field_type': 'number',
                    'label': 'Monthly Income',
                    'placeholder': 'Enter your monthly income',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Monthly income is required'},
                        {'rule_type': 'min_value', 'value': 0, 'error_message': 'Income must be positive'}
                    ],
                    'ui_config': {'prefix': '₱', 'decimal_places': 0, 'thousand_separator': True}
                }
            ]
        }
    
    @staticmethod
    def _generate_additional_info_form(step_name, step_config):
        """Generate additional information form"""
        return {
            'form_id': f'{step_config.get("form_id") or "additional_info_form"}',
            'form_title': step_name,
            'form_description': 'Please provide any additional information',
            'fields': [
                {
                    'field_id': 'additional_notes',
                    'field_type': 'textarea',
                    'label': 'Additional Notes',
                    'placeholder': 'Enter any additional information (optional)',
                    'is_required': False,
                    'validation_rules': [
                        {'rule_type': 'max_length', 'value': 500, 'error_message': 'Notes cannot exceed 500 characters'}
                    ],
                    'ui_config': {'max_lines': 5, 'min_lines': 3}
                }
            ]
        }
    
    @staticmethod
    def _generate_ekyc_form(step_name, step_config):
        """Generate eKYC verification form"""
        return {
            'form_id': f'{step_config.get("form_id") or "ekyc_form"}',
            'form_title': step_name,
            'form_description': 'Please verify your identity',
            'fields': [
                {
                    'field_id': 'valid_id_type',
                    'field_type': 'dropdown',
                    'label': 'Valid ID Type',
                    'placeholder': 'Select ID type',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Valid ID type is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/valid-id-type',
                            'value_field': 'value',
                            'label_field': 'label'
                        }
                    }
                },
                {
                    'field_id': 'id_number',
                    'field_type': 'text',
                    'label': 'ID Number',
                    'placeholder': 'Enter your ID number',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'ID number is required'}
                    ],
                    'ui_config': {}
                },
                {
                    'field_id': 'id_upload',
                    'field_type': 'file_upload',
                    'label': 'Upload ID Document',
                    'placeholder': 'Upload a clear photo of your valid ID',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'ID document is required'}
                    ],
                    'ui_config': {
                        'allowed_types': ['image/jpeg', 'image/png', 'application/pdf'],
                        'max_size_mb': 5
                    }
                }
            ]
        }
    
    @staticmethod
    def _generate_upload_documents_form(step_name, step_config):
        """Generate document upload form"""
        return {
            'form_id': f'{step_config.get("form_id") or "upload_documents_form"}',
            'form_title': step_name,
            'form_description': 'Please upload required documents',
            'fields': [
                {
                    'field_id': 'income_document',
                    'field_type': 'file_upload',
                    'label': 'Income Document',
                    'placeholder': 'Upload proof of income (payslip, ITR, etc.)',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Income document is required'}
                    ],
                    'ui_config': {
                        'allowed_types': ['image/jpeg', 'image/png', 'application/pdf'],
                        'max_size_mb': 10
                    }
                },
                {
                    'field_id': 'additional_documents',
                    'field_type': 'file_upload',
                    'label': 'Additional Documents (Optional)',
                    'placeholder': 'Upload any additional supporting documents',
                    'is_required': False,
                    'validation_rules': [],
                    'ui_config': {
                        'allowed_types': ['image/jpeg', 'image/png', 'application/pdf'],
                        'max_size_mb': 10,
                        'multiple': True
                    }
                }
            ]
        }
    
    @staticmethod
    def _generate_loan_calculator_form(step_name, step_config):
        """Generate loan calculator form"""
        return {
            'form_id': f'{step_config.get("form_id") or "loan_calculator_form"}',
            'form_title': step_name,
            'form_description': 'Calculate your loan amount and terms',
            'fields': [
                {
                    'field_id': 'loan_amount',
                    'field_type': 'number',
                    'label': 'Loan Amount',
                    'placeholder': 'Enter desired loan amount',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Loan amount is required'},
                        {'rule_type': 'min_value', 'value': 10000, 'error_message': 'Minimum loan amount is ₱10,000'},
                        {'rule_type': 'max_value', 'value': 10000000, 'error_message': 'Maximum loan amount is ₱10,000,000'}
                    ],
                    'ui_config': {'prefix': '₱', 'decimal_places': 0, 'thousand_separator': True}
                },
                {
                    'field_id': 'loan_purpose',
                    'field_type': 'dropdown',
                    'label': 'Loan Purpose',
                    'placeholder': 'Select loan purpose',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Loan purpose is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'static',
                            'endpoint': '/api/v1/lov/loan-purpose',
                            'value_field': 'value',
                            'label_field': 'label'
                        }
                    }
                },
                {
                    'field_id': 'loan_tenor',
                    'field_type': 'dropdown',
                    'label': 'Loan Tenor',
                    'placeholder': 'Select loan tenor',
                    'is_required': True,
                    'validation_rules': [
                        {'rule_type': 'required', 'error_message': 'Loan tenor is required'}
                    ],
                    'ui_config': {
                        'lov_config': {
                            'lov_type': 'dynamic',
                            'endpoint': '/api/v1/lov/loan-tenor',
                            'value_field': 'value',
                            'label_field': 'label',
                            'dependencies': [
                                {'field_id': 'loan_amount', 'param_name': 'loan_amount', 'required': False},
                                {'field_id': 'loan_purpose', 'param_name': 'loan_purpose', 'required': False}
                            ]
                        }
                    }
                }
            ]
        }
    
    @staticmethod
    def _generate_default_form(step_id, step_name):
        """Generate a default form for unknown step types"""
        return {
            'form_id': f'{step_id}_form',
            'form_title': step_name,
            'form_description': f'Please complete the {step_name} step',
            'fields': [
                {
                    'field_id': 'notes',
                    'field_type': 'textarea',
                    'label': 'Notes',
                    'placeholder': 'Enter any information',
                    'is_required': False,
                    'validation_rules': [],
                    'ui_config': {'max_lines': 5, 'min_lines': 2}
                }
            ]
        }

