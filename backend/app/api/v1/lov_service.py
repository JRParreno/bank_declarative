"""LOV (List of Values) Service - Provides static and dynamic LOV data"""


class LOVService:
    """Service for managing LOV data"""
    
    # Personal Information LOVs
    MARITAL_STATUS = [
        {'value': 'SINGLE', 'label': 'Single'},
        {'value': 'MARRIED', 'label': 'Married'},
        {'value': 'DIVORCED', 'label': 'Divorced'},
        {'value': 'WIDOWED', 'label': 'Widowed'},
        {'value': 'SEPARATED', 'label': 'Separated'},
    ]
    
    CITIZENSHIP = [
        {'value': 'FILIPINO', 'label': 'Filipino'},
        {'value': 'DUAL', 'label': 'Dual Citizenship'},
        {'value': 'FOREIGN', 'label': 'Foreign'},
    ]
    
    GENDER = [
        {'value': 'MALE', 'label': 'Male'},
        {'value': 'FEMALE', 'label': 'Female'},
        {'value': 'OTHER', 'label': 'Other'},
        {'value': 'PREFER_NOT_TO_SAY', 'label': 'Prefer not to say'},
    ]
    
    EDUCATIONAL_ATTAINMENT = [
        {'value': 'ELEMENTARY', 'label': 'Elementary'},
        {'value': 'HIGH_SCHOOL', 'label': 'High School'},
        {'value': 'VOCATIONAL', 'label': 'Vocational'},
        {'value': 'COLLEGE', 'label': 'College'},
        {'value': 'BACHELORS', 'label': "Bachelor's Degree"},
        {'value': 'MASTERS', 'label': "Master's Degree"},
        {'value': 'DOCTORATE', 'label': 'Doctorate'},
    ]
    
    VALID_ID_TYPE = [
        {'value': 'PASSPORT', 'label': 'Passport'},
        {'value': 'DRIVERS_LICENSE', 'label': "Driver's License"},
        {'value': 'PHILHEALTH', 'label': 'PhilHealth ID'},
        {'value': 'SSS', 'label': 'SSS ID'},
        {'value': 'TIN', 'label': 'TIN ID'},
        {'value': 'POSTAL_ID', 'label': 'Postal ID'},
        {'value': 'VOTERS_ID', 'label': "Voter's ID"},
        {'value': 'NATIONAL_ID', 'label': 'National ID'},
        {'value': 'SENIOR_CITIZEN_ID', 'label': 'Senior Citizen ID'},
    ]
    
    # Region/City/Barangay - Mock data (in production, this would come from database)
    REGIONS = [
        {'value': 'NCR', 'label': 'National Capital Region (NCR)'},
        {'value': 'REGION_1', 'label': 'Ilocos Region'},
        {'value': 'REGION_2', 'label': 'Cagayan Valley'},
        {'value': 'REGION_3', 'label': 'Central Luzon'},
        {'value': 'REGION_4A', 'label': 'CALABARZON'},
        {'value': 'REGION_4B', 'label': 'MIMAROPA'},
        {'value': 'REGION_5', 'label': 'Bicol Region'},
        {'value': 'REGION_6', 'label': 'Western Visayas'},
        {'value': 'REGION_7', 'label': 'Central Visayas'},
        {'value': 'REGION_8', 'label': 'Eastern Visayas'},
        {'value': 'REGION_9', 'label': 'Zamboanga Peninsula'},
        {'value': 'REGION_10', 'label': 'Northern Mindanao'},
        {'value': 'REGION_11', 'label': 'Davao Region'},
        {'value': 'REGION_12', 'label': 'SOCCSKSARGEN'},
        {'value': 'REGION_13', 'label': 'Caraga'},
        {'value': 'ARMM', 'label': 'Autonomous Region in Muslim Mindanao'},
        {'value': 'CAR', 'label': 'Cordillera Administrative Region'},
    ]
    
    # Mock city data - depends on region
    CITIES_BY_REGION = {
        'NCR': [
            {'value': 'MNL', 'label': 'Manila', 'region_code': 'NCR'},
            {'value': 'QC', 'label': 'Quezon City', 'region_code': 'NCR'},
            {'value': 'MAKATI', 'label': 'Makati', 'region_code': 'NCR'},
            {'value': 'TAGUIG', 'label': 'Taguig', 'region_code': 'NCR'},
            {'value': 'PASAY', 'label': 'Pasay', 'region_code': 'NCR'},
            {'value': 'MANDALUYONG', 'label': 'Mandaluyong', 'region_code': 'NCR'},
        ],
        'REGION_4A': [
            {'value': 'LAGUNA', 'label': 'Laguna', 'region_code': 'REGION_4A'},
            {'value': 'CAVITE', 'label': 'Cavite', 'region_code': 'REGION_4A'},
            {'value': 'BATANGAS', 'label': 'Batangas', 'region_code': 'REGION_4A'},
        ],
        # Add more cities as needed
    }
    
    # Mock barangay data - depends on city
    BARANGAYS_BY_CITY = {
        'MNL': [
            {'value': 'BGY001', 'label': 'Barangay 1', 'city_code': 'MNL'},
            {'value': 'BGY002', 'label': 'Barangay 2', 'city_code': 'MNL'},
            {'value': 'BGY003', 'label': 'Barangay 3', 'city_code': 'MNL'},
        ],
        'QC': [
            {'value': 'DILIMAN', 'label': 'Diliman', 'city_code': 'QC'},
            {'value': 'CUBAO', 'label': 'Cubao', 'city_code': 'QC'},
            {'value': 'KAMUNING', 'label': 'Kamuning', 'city_code': 'QC'},
        ],
        # Add more barangays as needed
    }
    
    # Employment Information LOVs
    EMPLOYMENT_STATUS = [
        {'value': 'REGULAR', 'label': 'Regular/Permanent'},
        {'value': 'CONTRACTUAL', 'label': 'Contractual'},
        {'value': 'PROBATIONARY', 'label': 'Probationary'},
        {'value': 'PART_TIME', 'label': 'Part-Time'},
        {'value': 'FREELANCE', 'label': 'Freelance'},
        {'value': 'SELF_EMPLOYED', 'label': 'Self-Employed'},
        {'value': 'UNEMPLOYED', 'label': 'Unemployed'},
    ]
    
    EMPLOYMENT_TYPE = [
        {'value': 'PRIVATE', 'label': 'Private'},
        {'value': 'GOVERNMENT', 'label': 'Government'},
        {'value': 'OFW', 'label': 'Overseas Filipino Worker (OFW)'},
        {'value': 'BUSINESS_OWNER', 'label': 'Business Owner'},
    ]
    
    INDUSTRY = [
        {'value': 'BANKING_FINANCE', 'label': 'Banking and Finance'},
        {'value': 'GOVERNMENT', 'label': 'Government'},
        {'value': 'EDUCATION', 'label': 'Education'},
        {'value': 'HEALTHCARE', 'label': 'Healthcare'},
        {'value': 'IT_TECHNOLOGY', 'label': 'IT and Technology'},
        {'value': 'RETAIL', 'label': 'Retail'},
        {'value': 'MANUFACTURING', 'label': 'Manufacturing'},
        {'value': 'CONSTRUCTION', 'label': 'Construction'},
        {'value': 'REAL_ESTATE', 'label': 'Real Estate'},
        {'value': 'HOSPITALITY_TOURISM', 'label': 'Hospitality and Tourism'},
        {'value': 'OTHER', 'label': 'Other'},
    ]
    
    OCCUPATION = [
        {'value': 'MANAGER', 'label': 'Manager'},
        {'value': 'SUPERVISOR', 'label': 'Supervisor'},
        {'value': 'ASSOCIATE', 'label': 'Associate'},
        {'value': 'EXECUTIVE', 'label': 'Executive'},
        {'value': 'PROFESSIONAL', 'label': 'Professional'},
        {'value': 'TECHNICIAN', 'label': 'Technician'},
        {'value': 'CLERK', 'label': 'Clerk'},
        {'value': 'OTHER', 'label': 'Other'},
    ]
    
    BUSINESS_TYPE = [
        {'value': 'SOLE_PROPRIETORSHIP', 'label': 'Sole Proprietorship'},
        {'value': 'PARTNERSHIP', 'label': 'Partnership'},
        {'value': 'CORPORATION', 'label': 'Corporation'},
        {'value': 'COOPERATIVE', 'label': 'Cooperative'},
        {'value': 'OTHER', 'label': 'Other'},
    ]
    
    YEARS_IN_EMPLOYMENT = [
        {'value': 'LESS_THAN_1', 'label': 'Less than 1 year'},
        {'value': '1_TO_2', 'label': '1 to 2 years'},
        {'value': '3_TO_5', 'label': '3 to 5 years'},
        {'value': '6_TO_10', 'label': '6 to 10 years'},
        {'value': 'MORE_THAN_10', 'label': 'More than 10 years'},
    ]
    
    # Loan Information LOVs
    LOAN_PURPOSE = [
        {'value': 'HOME_RENOVATION', 'label': 'Home Renovation'},
        {'value': 'DEBT_CONSOLIDATION', 'label': 'Debt Consolidation'},
        {'value': 'EDUCATION', 'label': 'Education'},
        {'value': 'MEDICAL_EXPENSES', 'label': 'Medical Expenses'},
        {'value': 'BUSINESS', 'label': 'Business'},
        {'value': 'OTHER', 'label': 'Other'},
    ]
    
    LOAN_TENOR = [
        {'value': '6_MONTHS', 'label': '6 Months'},
        {'value': '12_MONTHS', 'label': '12 Months'},
        {'value': '24_MONTHS', 'label': '24 Months'},
        {'value': '36_MONTHS', 'label': '36 Months'},
        {'value': '48_MONTHS', 'label': '48 Months'},
        {'value': '60_MONTHS', 'label': '60 Months'},
    ]
    
    # LOV Registry
    LOV_REGISTRY = {
        # Personal Information
        'marital_status': MARITAL_STATUS,
        'citizenship': CITIZENSHIP,
        'gender': GENDER,
        'educational_attainment': EDUCATIONAL_ATTAINMENT,
        'valid_id_type': VALID_ID_TYPE,
        'regions': REGIONS,
        
        # Employment Information
        'employment_status': EMPLOYMENT_STATUS,
        'employment_type': EMPLOYMENT_TYPE,
        'industry': INDUSTRY,
        'occupation': OCCUPATION,
        'business_type': BUSINESS_TYPE,
        'years_in_employment': YEARS_IN_EMPLOYMENT,
        
        # Loan Information
        'loan_purpose': LOAN_PURPOSE,
        'loan_tenor': LOAN_TENOR,
    }
    
    def get_lov(self, lov_name, dependencies=None):
        """
        Get LOV data by name with optional dependencies
        
        Args:
            lov_name: Name of the LOV (e.g., 'cities', 'barangays')
            dependencies: Dictionary of dependency parameters (e.g., {'region_code': 'NCR', 'city_code': 'MNL'})
        
        Returns:
            List of LOV options or None if not found
        """
        dependencies = dependencies or {}
        
        # Handle dynamic LOVs with dependencies
        if lov_name == 'cities':
            region_code = dependencies.get('region_code') or dependencies.get('region')
            if region_code:
                return self.CITIES_BY_REGION.get(region_code, [])
            return []
        
        elif lov_name == 'barangays':
            city_code = dependencies.get('city_code') or dependencies.get('city')
            if city_code:
                return self.BARANGAYS_BY_CITY.get(city_code, [])
            return []
        
        # Handle static LOVs
        elif lov_name in self.LOV_REGISTRY:
            return self.LOV_REGISTRY[lov_name]
        
        return None

