# Backend Design - Declarative Bank Application

## Overview

This document details the backend (Flask) design for the declarative bank application system. The backend is responsible for providing product configurations, form definitions, validation rules, and processing application submissions.

---

## 1. Data Models

### Product Configuration

```json
{
  "product_id": "credit_card_001",
  "product_name": "Premium Credit Card",
  "product_type": "credit_card",
  "steps": [
    {
      "step_id": "personal_info",
      "step_order": 1,
      "step_name": "Personal Information",
      "step_description": "Please provide your personal details",
      "form_id": "personal_info_form",
      "is_required": true,
      "next_step_condition": null
    }
  ]
}
```

### Form Configuration

Complete form configuration with fields, validation rules, and LOV configurations. (See full details in main DESIGN.md)

### Field Types Supported

- `text` - Standard text input
- `email` - Email input with validation
- `phone` - Phone number input
- `number` - Numeric input
- `date` - Date picker
- `dropdown` - Select from options (with List of Values support)
- `radio` - Radio button group
- `checkbox` - Checkbox group
- `file_upload` - File upload (documents, images)
- `address` - Address input with sub-fields
- `textarea` - Multi-line text

### Validation Rules

- `required` - Field must be filled
- `min_length` / `max_length` - String length constraints
- `min_value` / `max_value` - Numeric constraints
- `email` - Email format validation
- `regex` - Custom regex pattern
- `date_range` - Date within range
- `age` - Age calculation from date
- `custom_async` - Server-side validation endpoint
- `dedup_check` - Deduplication validation (checks for duplicate applications)

---

## 2. API Endpoints

### Product Configuration

#### 1. Get Product Configuration
```
GET /api/v1/products/{product_id}/configuration

Response:
{
  "success": true,
  "data": {
    "product": { ... },  // Product configuration
    "forms": [ ... ]     // All forms for this product
  }
}
```

#### 2. Get Form Configuration
```
GET /api/v1/forms/{form_id}

Response:
{
  "success": true,
  "data": {
    "form": { ... }      // Form configuration
  }
}
```

#### 3. Get Application Source Configuration
```
GET /api/v1/products/{product_id}/sources

Response:
{
  "success": true,
  "default_source": "DIGITAL",
  "available_sources": [
    {
      "source": "DIGITAL",
      "label": "Digital Application",
      "requires_metadata": false
    },
    {
      "source": "BRANCH",
      "label": "Branch Application",
      "requires_metadata": true,
      "metadata_fields": ["branch_id"]
    }
    // ... other sources
  ]
}
```

### QR Code Validation

#### 4.1. Validate QR Code
```
POST /api/v1/qr-codes/validate

Request:
{
  "qr_code": "https://bank.com/apply?product=cc&source=qr&type=branch&code=abc123",
  "qr_data": {
    "product_id": "credit_card_001",
    "source_type": "QR_CODE_BRANCH", // or "QR_CODE_DIRECT_SALES"
    "branch_id": "branch_001", // Required if source_type is QR_CODE_BRANCH
    "sales_agent_id": "agent_456" // Required if source_type is QR_CODE_DIRECT_SALES
  }
}

Response (Valid):
{
  "success": true,
  "valid": true,
  "qr_code_id": "qr_123456",
  "product_id": "credit_card_001",
  "product_name": "Premium Credit Card",
  "application_source": "QR_CODE_BRANCH",
  "source_metadata": {
    "branch_id": "branch_001",
    "branch_name": "Manila Branch"
  },
  "expires_at": "2024-12-31T23:59:59Z",
  "max_uses": 100,
  "remaining_uses": 45
}

Response (Invalid):
{
  "success": false,
  "valid": false,
  "error": "invalid_qr_code",
  "message": "QR code is invalid or has expired"
}
```

### Application Management

#### 4. Submit Application
```
POST /api/v1/products/{product_id}/applications

Request:
{
  "step_data": {
    "personal_info": { ... },
    "employment_info": { ... },
    ...
  },
  "application_source": "DIGITAL", // "DIGITAL", "BRANCH", "DIRECT_SALES", "ADS", "QR_CODE_BRANCH", "QR_CODE_DIRECT_SALES"
  "source_metadata": {
    "qr_code_id": "qr_123456", // If source is QR_CODE_*
    "branch_id": "branch_001", // If source is BRANCH or QR_CODE_BRANCH
    "sales_agent_id": "agent_456", // If source is DIRECT_SALES or QR_CODE_DIRECT_SALES
    "ad_campaign_id": "campaign_789" // If source is ADS
  }
}

Response:
{
  "success": true,
  "application_id": "app_123456",
  "status": "submitted",
  "next_actions": []
}
```

### OTP Validation

#### 7. Send OTP
```
POST /api/v1/applications/{application_id}/otp/send

Request:
{
  "phone_number": "+1234567890",
  "delivery_method": "sms"
}

Response:
{
  "success": true,
  "otp_session_id": "otp_session_123",
  "expires_at": "2024-01-15T10:35:00Z",
  "delivery_method": "sms",
  "resend_available_at": "2024-01-15T10:33:00Z",
  "attempts_remaining": 3,
  "is_locked": false
}
```

#### 8. Verify OTP and Check Decline Scenarios
```
POST /api/v1/applications/{application_id}/otp/verify

Request:
{
  "otp_session_id": "otp_session_123",
  "otp_code": "123456",
  "step_id": "basic_details"
}

Response (OTP Locked):
{
  "success": false,
  "valid": false,
  "locked": true,
  "lock_expires_at": "2024-01-15T10:40:00Z",
  "message": "OTP verification locked. Please try again after 5 minutes."
}

Response (Invalid OTP - attempts remaining):
{
  "success": false,
  "valid": false,
  "attempts_remaining": 2,
  "attempts_used": 1,
  "message": "Invalid OTP code. 2 attempts remaining."
}

Response (Invalid OTP - max attempts reached):
{
  "success": false,
  "valid": false,
  "locked": true,
  "attempts_remaining": 0,
  "lock_expires_at": "2024-01-15T10:40:00Z",
  "message": "Maximum attempts reached. OTP verification locked for 5 minutes."
}

Response (Early/Hard Decline):
{
  "success": false,
  "valid": true,
  "declined": true,
  "decline_type": "early_decline", // or "hard_decline"
  "decline_reason": "age_requirement_not_met",
  "decline_message": "You do not meet the minimum age requirement for this product",
  "redirect_to": "/applications/declined?type=early&reason=age_requirement_not_met"
}

Response (Friendly Decline):
{
  "success": true,
  "valid": true,
  "declined": true,
  "decline_type": "friendly_decline",
  "decline_reason": "insufficient_income",
  "decline_message": "Based on your income, your application may be declined. You can continue if you wish.",
  "allow_continuation": true,
  "warning_message": "Your application may be declined, but you can continue if you wish"
}

Response (No Decline - with Prefill Available):
{
  "success": true,
  "valid": true,
  "declined": false,
  "prefill_available": true,
  "selected_source": "PRIME",
  "available_sources": ["PRIME", "TU"],
  "next_step": "prefill_preview"
}

Response (No Decline - no Prefill):
{
  "success": true,
  "valid": true,
  "declined": false,
  "prefill_available": false,
  "next_step": "employment_info"
}
```

### Deduplication

#### 9. Check Deduplication
```
POST /api/v1/applications/check-dedup

Request:
{
  "product_id": "credit_card_001",
  "first_name": "John",
  "last_name": "Doe",
  "date_of_birth": "1990-01-15",
  "phone_number": "+1234567890",
  "email": "john.doe@example.com"
}

Response (Duplicate Found - Incomplete Application):
{
  "success": true,
  "is_duplicate": true,
  "existing_application_id": "app_existing_123",
  "existing_application_status": "incomplete",
  "completion_percentage": 65,
  "redirect_to": "resumption_flow",
  "redirect_url": "/applications/app_existing_123/resume",
  "message": "An incomplete application was found. You can resume from where you left off."
}

Response (Duplicate Found - Complete Application):
{
  "success": true,
  "is_duplicate": true,
  "existing_application_id": "app_existing_123",
  "existing_application_status": "completed",
  "completion_percentage": 100,
  "redirect_to": "status_inquiry",
  "redirect_url": "/applications/app_existing_123/status",
  "message": "An application with these details already exists."
}

Response (No Duplicate):
{
  "success": true,
  "is_duplicate": false
}
```

### Prefill (PRIME, TU, DEPO)

#### 10. Check Prefill Availability
```
POST /api/v1/applications/{application_id}/prefill/check

Request:
{
  "phone_number": "+1234567890",
  "email": "john.doe@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "date_of_birth": "1990-01-15"
}

Response:
{
  "success": true,
  "prefill_available": true,
  "selected_source": "PRIME",
  "selected_source_info": {
    "source": "PRIME",
    "source_name": "Prime Credit System",
    "match_confidence": 0.92,
    "available_fields": [
      "first_name",
      "last_name",
      "date_of_birth",
      "email",
      "phone_number",
      "city",
      "barangay"
    ],
    "last_updated": "2024-01-12T10:00:00Z"
  },
  "available_sources": [
    {
      "source": "PRIME",
      "source_name": "Prime Credit System",
      "match_confidence": 0.92,
      "priority": 1,
      "available_fields": [...]
    },
    {
      "source": "TU",
      "source_name": "TransUnion Credit Bureau",
      "match_confidence": 0.88,
      "priority": 2,
      "available_fields": [...]
    },
    {
      "source": "DEPO",
      "source_name": "Depository Account",
      "match_confidence": 0.95,
      "priority": 3,
      "available_fields": [...]
    }
  ]
}

Response (No Prefill Available):
{
  "success": true,
  "prefill_available": false,
  "available_sources": []
}
```

**Note**: Backend automatically selects source based on priority hierarchy: PRIME (priority 1) > TU (priority 2) > DEPO (priority 3)

#### 11. Get Prefill Data (Automatic Selection by Priority)
```
POST /api/v1/applications/{application_id}/prefill/get

Request:
{
  "selected_source": "PRIME" // Automatically selected based on hierarchy: PRIME > TU > DEPO
}

Response:
{
  "success": true,
  "prefill_data": {
    "first_name": "John",
    "last_name": "Doe",
    "date_of_birth": "1990-01-15",
    "email": "john.doe@example.com",
    "phone_number": "+1234567890",
    "city": "MNL",
    "barangay": "BAR001"
  },
  "source_used": {
    "source": "PRIME",
    "source_name": "Prime Credit System",
    "priority": 1
  },
  "preview": {
    "total_fields": 8,
    "filled_fields": 8,
    "existing_data_overridden": 2
  }
}
```

### List of Values (LOV)

#### 6. Get List of Values (LOV)
```
GET /api/v1/lov/{lov_name}?{dependency_params}

Example: GET /api/v1/lov/cities
Example: GET /api/v1/lov/barangays?city_code=MNL
Example: GET /api/v1/lov/loan_tenors?loan_amount=100000&loan_purpose=home_renovation

Response:
{
  "success": true,
  "data": [
    {
      "value": "MNL",
      "label": "Manila"
    },
    {
      "value": "CBN",
      "label": "Cebu"
    }
  ]
}
```

### Status Inquiry

#### 5. Get Application Status
```
GET /api/v1/applications/{application_id}/status

Response:
{
  "success": true,
  "data": {
    "application_id": "app_123456",
    "product_id": "credit_card_001",
    "product_name": "Premium Credit Card",
    "status": "under_review",
    "status_message": "Your application is currently under review",
    "created_at": "2024-01-15T10:30:00Z",
    "updated_at": "2024-01-15T11:00:00Z",
    "submitted_at": "2024-01-15T10:45:00Z",
    "timeline": [
      {
        "status": "submitted",
        "status_label": "Application Submitted",
        "timestamp": "2024-01-15T10:45:00Z",
        "description": "Your application has been submitted successfully",
        "is_completed": true
      },
      {
        "status": "under_review",
        "status_label": "Under Review",
        "timestamp": "2024-01-15T11:00:00Z",
        "description": "Your application is being reviewed by our team",
        "is_completed": false,
        "is_current": true
      }
    ],
    "current_step": "under_review",
    "completion_percentage": 50,
    "next_actions": [
      {
        "action": "wait_for_review",
        "message": "Please wait for our team to review your application",
        "estimated_time": "3-5 business days"
      }
    ],
    "documents_required": [],
    "documents_received": [...]
  }
}
```

#### 5.1. Search Application by Reference
```
POST /api/v1/applications/search

Request:
{
  "search_type": "phone_number", // "phone_number", "email", "application_id", "reference_number"
  "search_value": "+1234567890",
  "product_id": "credit_card_001" // Optional
}

Response:
{
  "success": true,
  "data": {
    "applications": [
      {
        "application_id": "app_123456",
        "product_id": "credit_card_001",
        "product_name": "Premium Credit Card",
        "status": "under_review",
        "created_at": "2024-01-15T10:30:00Z",
        "reference_number": "REF-2024-00123456"
      }
    ],
    "total_count": 1
  }
}
```

#### 5.2. Get Status Inquiry (With OTP Verification)
```
POST /api/v1/applications/{application_id}/status-inquiry/initiate

Request:
{
  "phone_number": "+1234567890",
  "email": "john.doe@example.com"
}

Response:
{
  "success": true,
  "inquiry_session_id": "inquiry_session_123",
  "otp_required": true,
  "otp_session_id": "otp_session_123",
  "delivery_method": "sms"
}
```

#### 5.3. Verify OTP and Get Status Details
```
POST /api/v1/applications/{application_id}/status-inquiry/verify

Request:
{
  "inquiry_session_id": "inquiry_session_123",
  "otp_session_id": "otp_session_123",
  "otp_code": "123456"
}

Response:
{
  "success": true,
  "verified": true,
  "status_data": {
    // Same structure as GET /api/v1/applications/{application_id}/status
  }
}
```

### Loan Calculation (Personal Loan)

#### 17. Calculate Loan (Personal Loan)
```
POST /api/v1/products/{product_id}/calculate

Request:
{
  "loan_amount": 100000,
  "loan_purpose": "home_renovation",
  "loan_tenor": "12_months"
}

Response:
{
  "success": true,
  "calculation_result": {
    "loan_amount": 100000,
    "loan_purpose": "home_renovation",
    "loan_tenor": "12_months",
    "annual_interest_rate": 12.5,
    "monthly_payment_amount": 8933.33,
    "total_interest_amount": 7200.00,
    "total_payable_amount": 107200.00,
    "effective_interest_rate": 13.2,
    "calculation_date": "2024-01-15T10:30:00Z"
  },
  "terms": {
    "min_loan_amount": 10000,
    "max_loan_amount": 5000000,
    "available_tenors": ["6_months", "12_months", "24_months", "36_months"],
    "interest_rate_range": {
      "min": 10.5,
      "max": 18.0
    }
  }
}
```

### eKYC Verification

#### 12. Check eKYC Status
```
POST /api/v1/applications/{application_id}/ekyc/check

Response:
{
  "success": true,
  "ekyc_required": true,
  "ekyc_completed": false,
  "change_device_available": true
}
```

#### 13. Initiate eKYC
```
POST /api/v1/applications/{application_id}/ekyc/initiate

Request:
{
  "device_id": "device_123"
}

Response:
{
  "success": true,
  "ekyc_session_id": "ekyc_session_123",
  "ekyc_url": "https://ekyc-provider.com/session/abc123",
  "change_device_url": "/applications/{application_id}/ekyc/change-device"
}
```

#### 14. Verify eKYC (TODO - Mocked for Development)
```
POST /api/v1/applications/{application_id}/ekyc/verify

Request:
{
  "ekyc_session_id": "ekyc_session_123",
  "verification_data": { ... }
}

Response (Mocked - Always Pass):
{
  "success": true,
  "verified": true,
  "mock_mode": true,
  "message": "TODO: Integrate actual eKYC validation. Currently mocked for development.",
  "validation_timestamp": "2024-01-15T10:30:00Z"
}
```

#### 15. Change Device for eKYC
```
POST /api/v1/applications/{application_id}/ekyc/change-device

Request:
{
  "new_device_id": "device_456"
}

Response:
{
  "success": true,
  "new_ekyc_url": "https://ekyc-provider.com/session/xyz789",
  "message": "New eKYC session created for new device"
}
```

### Document Upload

#### 16. Upload Income Documents
```
POST /api/v1/applications/{application_id}/documents/upload

Request:
FormData with files

Response:
{
  "success": true,
  "uploaded_files": [
    {
      "file_id": "file_123",
      "file_name": "pay_slip_january.pdf",
      "file_size": 1024000,
      "uploaded_at": "2024-01-15T10:30:00Z"
    }
  ],
  "total_files": 1,
  "max_files": 5
}
```

### LOV Management (Admin)

#### 18. Get All LOVs (Admin/Seeder)
```
GET /api/v1/admin/lovs?category={category}

Response:
{
  "success": true,
  "data": {
    "lovs": [
      {
        "lov_id": "marital_status",
        "category": "personal_information",
        "lov_name": "Marital Status",
        "values": [...]
      }
    ]
  }
}
```

#### 19. Create/Update LOV (Admin/Seeder)
```
POST /api/v1/admin/lovs

Request:
{
  "lov_id": "marital_status",
  "category": "personal_information",
  "lov_name": "Marital Status",
  "values": [...]
}

Response:
{
  "success": true,
  "message": "LOV created/updated successfully"
}
```

#### 20. Bulk Import LOVs from Seeder (Admin)
```
POST /api/v1/admin/lovs/seed

Request:
{
  "seeder_file": "<file_upload>",
  "overwrite_existing": false
}

Response:
{
  "success": true,
  "imported_count": 15,
  "updated_count": 3,
  "skipped_count": 0
}
```

#### 21. Generate Seeder File (Admin)
```
POST /api/v1/admin/lovs/generate-seeder

Request:
{
  "categories": ["personal_information", "employment_information"],
  "output_format": "json"
}

Response:
{
  "success": true,
  "seeder_file_url": "/downloads/lov_seeder_20240115.json",
  "generated_at": "2024-01-15T10:00:00Z"
}
```

---

## 3. Application Source Tracking

### Purpose
Track the origin/source of each application for analytics, commission tracking, and business intelligence.

### Application Sources

**Available Sources:**
1. **DIGITAL** (Default)
   - Direct application from web/mobile app
   - No metadata required

2. **BRANCH**
   - Application initiated at a physical branch
   - Required metadata: `branch_id`

3. **DIRECT_SALES**
   - Application through direct sales agent
   - Required metadata: `sales_agent_id`

4. **ADS**
   - Application from advertisement campaign
   - Required metadata: `ad_campaign_id`

5. **QR_CODE_BRANCH**
   - Application via QR code scanned at branch
   - Required metadata: `qr_code_id`, `branch_id`
   - QR code encodes branch information

6. **QR_CODE_DIRECT_SALES**
   - Application via QR code from sales agent
   - Required metadata: `qr_code_id`, `sales_agent_id`
   - QR code encodes sales agent information

### QR Code Format

QR codes contain encoded application data in URL format:

```
https://bank.com/apply?product={product_id}&source=qr&type={branch|direct_sales}&code={qr_code_id}&branch_id={branch_id}&agent_id={agent_id}
```

**Example QR Code URLs:**
- Branch QR: `https://bank.com/apply?product=credit_card_001&source=qr&type=branch&code=qr_abc123&branch_id=branch_001`
- Direct Sales QR: `https://bank.com/apply?product=credit_card_001&source=qr&type=direct_sales&code=qr_xyz789&agent_id=agent_456`

### QR Code Validation Logic

1. Extract QR code data from URL
2. Validate QR code exists in database
3. Check QR code is active and not expired
4. Verify QR code has remaining uses (if limited)
5. Validate product is still available
6. Verify branch/sales agent is valid (if applicable)
7. Return validated product and source information

### Implementation Notes

- **Default Source**: If no source is specified, default to "DIGITAL"
- **Source Persistence**: Source and metadata stored with application and included in submission payload
- **QR Code Metadata**: QR codes can encode branch or sales agent information for commission/attribution tracking
- **Source Validation**: Backend validates source metadata (branch exists, agent exists, etc.) before accepting application

---

## 4. LOV (List of Values) System

### Essential LOV Categories

#### Personal Information LOVs
- **Marital Status**: Single, Married, Divorced, Widowed, Separated
- **Citizenship**: Filipino (default), American, Chinese, Japanese, Korean, Other
- **Gender**: Male, Female, Prefer not to say
- **Educational Attainment**: Elementary, High School, Vocational, Bachelor's Degree, Master's Degree, Doctorate
- **Valid ID Type**: SSS ID, PhilHealth ID, Passport, Driver's License, Postal ID, PRC ID, TIN ID, National ID, Voter's ID
- **Region**: All Philippine regions (NCR, CAR, Region I-XIII, etc.)
- **City**: Dynamic LOV - depends on selected region
- **Barangay**: Dynamic LOV - depends on selected city

#### Employment Information LOVs
- **Employment Status**: Employed, Self-Employed, Business Owner, Unemployed, Retired, Student, OFW
- **Employment Type**: Regular/Permanent, Contractual, Probationary, Part-Time, Freelance
- **Industry/Sector**: Banking and Finance, Government, Education, Healthcare, IT and Technology, Retail, Manufacturing, Construction, Real Estate, Hospitality and Tourism, Other
- **Occupation/Position**: Manager, Supervisor, Associate, Executive, Professional, Technician, Clerk, Other
- **Business Type**: Sole Proprietorship, Partnership, Corporation, Cooperative, Other (for self-employed/business owners)
- **Years in Current Employment**: Less than 1 year, 1 to 2 years, 3 to 5 years, 6 to 10 years, More than 10 years

#### Loan Information LOVs
- **Loan Purpose**: Home Renovation, Debt Consolidation, Education, Medical Expenses, Business, Other
- **Loan Tenor**: Dynamic LOV - depends on loan amount and purpose (6 months, 12 months, 24 months, 36 months, etc.)

**Note**: Actual LOV values should be seeded via the LOV Seeder system (see below). The above lists are reference categories.

### LOV Seeder and Generator System

#### Purpose
Automatically generate and seed LOV (List of Values) configurations for bank applications. This system enables:
- Consistent LOV data across products
- Easy maintenance and updates
- Version control of LOV configurations
- Bulk import/export capabilities

#### Seeder Configuration Structure

```json
{
  "seeder_config": {
    "version": "1.0.0",
    "last_updated": "2024-01-15T10:00:00Z",
    "generated_by": "system",
    "lov_definitions": [
      {
        "lov_id": "marital_status",
        "category": "personal_information",
        "lov_name": "Marital Status",
        "lov_type": "static",
        "description": "Marital status options for personal information",
        "values": [
          { "code": "...", "label": "...", "order": 1 }
        ],
        "default_value": null,
        "is_active": true,
        "metadata": {
          "used_in_forms": ["personal_info_form", "basic_details_form"],
          "used_in_products": ["credit_card", "personal_loan", "car_loan"]
        }
      }
    ]
  }
}
```

**Note**: Actual seeder values should be maintained in the backend seeder files or database. The design document only references the structure.

#### Generator Script Structure

```python
# Backend (Flask) - lov_seeder.py

class LOVSeeder:
    """Generate and seed LOV configurations"""
    
    # Predefined LOV templates organized by category
    LOV_TEMPLATES = {
        'personal_information': {
            'marital_status': {...},
            'citizenship': {...},
            'gender': {...},
            'educational_attainment': {...},
            'valid_id_type': {...},
            'region': {...},
            'city': {'type': 'dynamic', 'endpoint': '/api/v1/lov/cities'},
            'barangay': {'type': 'dynamic', 'endpoint': '/api/v1/lov/barangays'}
        },
        'employment_information': {
            'employment_status': {...},
            'employment_type': {...},
            'industry': {...},
            'occupation': {...},
            'business_type': {...},
            'years_in_current_employment': {...}
        },
        'loan_information': {
            'loan_purpose': {...},
            'loan_tenor': {'type': 'dynamic', 'endpoint': '/api/v1/lov/loan_tenors'}
        }
    }
    
    @staticmethod
    def generate_seeder_file(output_path: str, lov_categories: List[str]):
        """Generate a seeder JSON file with specified LOV categories"""
        # Implementation: Generate seeder file from templates
        pass
    
    @staticmethod
    def seed_database(seeder_file_path: str):
        """Load LOV definitions from seeder file into database"""
        # Implementation: Load and save to database
        pass
    
    @staticmethod
    def export_from_database(categories: List[str] = None) -> dict:
        """Export current LOV data from database to seeder format"""
        # Implementation: Export from DB
        pass
```

#### CLI Tool for LOV Management

```bash
# Generate seeder file for all LOV categories
python -m cli.lov_seeder_cli generate

# Generate seeder file for specific categories
python -m cli.lov_seeder_cli generate --categories personal_information --categories employment_information

# Seed database from seeder file
python -m cli.lov_seeder_cli seed lov_seeder.json

# Export current LOVs from database
python -m cli.lov_seeder_cli export --output current_lovs.json
```

---

## 5. Backend Service Structure

### Recommended Flask Structure

```
backend/
├── app/
│   ├── __init__.py
│   ├── models/
│   │   ├── product.py
│   │   ├── form.py
│   │   ├── application.py
│   │   ├── lov.py
│   │   └── qr_code.py
│   ├── routes/
│   │   ├── products.py
│   │   ├── applications.py
│   │   ├── otp.py
│   │   ├── prefill.py
│   │   ├── lov.py
│   │   ├── status.py
│   │   └── admin.py
│   ├── services/
│   │   ├── product_service.py
│   │   ├── application_service.py
│   │   ├── validation_service.py
│   │   ├── otp_service.py
│   │   ├── decline_service.py
│   │   ├── dedup_service.py
│   │   ├── prefill_service.py
│   │   ├── lov_service.py
│   │   ├── qr_code_service.py
│   │   └── status_service.py
│   ├── utils/
│   │   ├── validators.py
│   │   └── lov_seeder.py
│   └── cli/
│       └── lov_seeder_cli.py
├── config.py
└── requirements.txt
```

---

## 6. Backend Processing Logic

### OTP Retry Logic

- **Resend Timer**: 3 minutes (180 seconds) - configurable
- **Max Attempts**: 3 - configurable
- **Lock Duration**: 5 minutes (300 seconds) after max attempts - configurable
- Backend tracks attempts and lock state per OTP session

### Decline Scenario Processing

After OTP verification, backend checks in order:
1. **Early Decline**: Age, blacklist, basic eligibility
2. **Hard Decline**: Fraud, identity verification, compliance issues
3. **Friendly Decline**: Income, credit limit, risk category
4. **No Decline**: Continue to prefill check

### Prefill Source Selection Logic

1. Query PRIME first (priority 1)
2. If PRIME available → Select PRIME
3. If PRIME not available → Query TU (priority 2)
4. If TU available → Select TU
5. If neither available → Query DEPO (priority 3)
6. If DEPO available → Select DEPO
7. Return selected source and availability info

### Deduplication Logic

1. Extract check fields from request
2. Query database for matching applications
3. If duplicate found:
   - Check completion percentage
   - If < 100% → Return `redirect_to: "resumption_flow"`
   - If 100% → Return `redirect_to: "status_inquiry"`
   - Frontend handles redirection based on backend response

---

## 7. Backend Responsibilities

### Configuration Management
- Provide product configurations
- Provide form configurations
- Manage LOV data
- Manage validation rules

### Business Logic
- OTP generation and verification
- Decline scenario evaluation
- Prefill source selection and data retrieval
- Deduplication checking
- Loan calculation (for Personal Loan)
- Application source validation

### Data Integration
- Integrate with DEPO system
- Integrate with TU (TransUnion)
- Integrate with PRIME system
- Integrate with decision engine (for prefill)
- Integrate with eKYC provider (TODO)

### Security & Validation
- QR code validation
- OTP security
- Source metadata validation
- Field-level validation (async)
- Document upload validation

---

## 8. Backend Implementation Notes

### Error Handling
- All endpoints should return consistent error format:
  ```json
  {
    "success": false,
    "error": "error_code",
    "message": "Human-readable error message"
  }
  ```

### Validation
- Server-side validation for all inputs
- Sanitize QR code data before processing
- Validate source metadata exists (branch_id, sales_agent_id, etc.)

### Performance
- Cache LOV data for static values
- Optimize prefill queries to external systems
- Rate limiting on OTP endpoints
- Database indexing on dedup check fields

### Security
- QR code expiration and usage limits
- OTP rate limiting and lockout
- Source metadata validation
- Secure file upload handling

