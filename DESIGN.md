# Declarative Bank Application Design - Overview

## Overview

This document provides a high-level overview of the declarative programming approach for a bank application that handles multiple financial products (Credit Card, Car Loan, Personal Loan, House Loan) with a unified, configurable application flow.

For detailed implementation specifications, please refer to:
- **DESIGN_BACKEND.md** - Backend (Flask) API design, endpoints, data models, and backend-specific logic
- **DESIGN_FRONTEND.md** - Frontend (Flutter + BLoC + go_router) architecture, components, state management, and UI design

## Core Principle

**Products are configured, not coded.** The backend defines the structure (steps, forms, fields, validations), and the frontend dynamically renders and processes them.

---

## 1. Architecture Overview

### High-Level Flow

```
User Selects Product → Backend Returns Product Configuration → 
Frontend Renders Steps Dynamically → User Fills Forms → 
Validate & Submit → Backend Processes Application
```

### Component Layers

1. **Backend (Flask)**: Product configuration API, validation rules, application submission
   - See **DESIGN_BACKEND.md** for detailed API specifications
2. **Frontend State Management (BLoC)**: Product configuration state, form state, navigation state
   - See **DESIGN_FRONTEND.md** for BLoC implementation details
3. **Frontend Routing (go_router)**: Dynamic routes based on product steps
   - See **DESIGN_FRONTEND.md** for routing configuration
4. **Frontend UI**: Declarative widgets that render based on configuration
   - See **DESIGN_FRONTEND.md** for UI component designs

---

## 2. Data Models Overview

### Configuration Structure

**Note**: For detailed data model specifications, see **DESIGN_BACKEND.md**.

The system uses JSON-based configurations for:

#### Product Configuration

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
    },
    {
      "step_id": "employment_info",
      "step_order": 2,
      "step_name": "Employment Information",
      "step_description": "Tell us about your employment",
      "form_id": "employment_form",
      "is_required": true,
      "next_step_condition": null
    },
    {
      "step_id": "additional_documents",
      "step_order": 3,
      "step_name": "Additional Documents",
      "step_description": "Upload required documents",
      "form_id": "document_upload_form",
      "is_required": false,
      "next_step_condition": {
        "field": "employment_type",
        "operator": "equals",
        "value": "self_employed"
      }
    },
    {
      "step_id": "review",
      "step_order": 4,
      "step_name": "Review & Submit",
      "step_description": "Review your information",
      "form_id": null,
      "is_required": true,
      "next_step_condition": null
    }
  ]
}
```

#### Form Configuration

```json
{
  "form_id": "personal_info_form",
  "form_title": "Personal Information",
  "fields": [
    {
      "field_id": "first_name",
      "field_type": "text",
      "label": "First Name",
      "placeholder": "Enter your first name",
      "is_required": true,
      "validation_rules": [
        {
          "rule_type": "required",
          "error_message": "First name is required"
        },
        {
          "rule_type": "min_length",
          "value": 2,
          "error_message": "First name must be at least 2 characters"
        },
        {
          "rule_type": "max_length",
          "value": 50,
          "error_message": "First name cannot exceed 50 characters"
        },
        {
          "rule_type": "regex",
          "pattern": "^[a-zA-Z\\s]+$",
          "error_message": "First name can only contain letters"
        }
      ],
      "ui_config": {
        "autocomplete": "given-name",
        "text_input_type": "text",
        "capitalization": "words"
      },
      "dependencies": null
    },
    {
      "field_id": "date_of_birth",
      "field_type": "date",
      "label": "Date of Birth",
      "placeholder": "Select your date of birth",
      "is_required": true,
      "validation_rules": [
        {
          "rule_type": "required",
          "error_message": "Date of birth is required"
        },
        {
          "rule_type": "date_range",
          "min_date": "1900-01-01",
          "max_date": "today",
          "error_message": "Invalid date of birth"
        },
        {
          "rule_type": "age",
          "min_age": 18,
          "error_message": "You must be at least 18 years old"
        }
      ],
      "ui_config": {
        "date_format": "dd/MM/yyyy",
        "first_date": "1900-01-01",
        "last_date": "today"
      },
      "dependencies": null
    },
    {
      "field_id": "email",
      "field_type": "email",
      "label": "Email Address",
      "placeholder": "Enter your email",
      "is_required": true,
      "validation_rules": [
        {
          "rule_type": "required",
          "error_message": "Email is required"
        },
        {
          "rule_type": "email",
          "error_message": "Please enter a valid email address"
        }
      ],
      "ui_config": {
        "autocomplete": "email",
        "text_input_type": "emailAddress",
        "keyboard_type": "email"
      },
      "dependencies": null
    },
    {
      "field_id": "phone_number",
      "field_type": "phone",
      "label": "Phone Number",
      "placeholder": "+1 (555) 123-4567",
      "is_required": true,
      "validation_rules": [
        {
          "rule_type": "required",
          "error_message": "Phone number is required"
        },
        {
          "rule_type": "regex",
          "pattern": "^\\+?[1-9]\\d{1,14}$",
          "error_message": "Please enter a valid phone number"
        }
      ],
      "ui_config": {
        "autocomplete": "tel",
        "text_input_type": "phone",
        "format_mask": "+1 (###) ###-####"
      },
      "dependencies": null
    },
    {
      "field_id": "annual_income",
      "field_type": "number",
      "label": "Annual Income",
      "placeholder": "Enter your annual income",
      "is_required": true,
      "validation_rules": [
        {
          "rule_type": "required",
          "error_message": "Annual income is required"
        },
        {
          "rule_type": "min_value",
          "value": 10000,
          "error_message": "Annual income must be at least $10,000"
        },
        {
          "rule_type": "max_value",
          "value": 10000000,
          "error_message": "Annual income cannot exceed $10,000,000"
        }
      ],
      "ui_config": {
        "prefix": "\$",
        "suffix": null,
        "decimal_places": 0,
        "thousand_separator": true
      },
      "dependencies": null
    }
  ]
}
```

#### Field Types Supported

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

#### List of Values (LOV) Configuration

Fields with `field_type: "dropdown"` can have dynamic options loaded from the backend. These options can depend on other field values (cascading dropdowns).

**Field Configuration with LOV:**

```json
{
  "field_id": "city",
  "field_type": "dropdown",
  "label": "City",
  "placeholder": "Select your city",
  "is_required": true,
  "validation_rules": [
    {
      "rule_type": "required",
      "error_message": "City is required"
    }
  ],
  "ui_config": {
    "lov_config": {
      "lov_type": "static",
      "endpoint": "/api/v1/lov/cities",
      "value_field": "city_code",
      "label_field": "city_name",
      "dependencies": null
    }
  },
  "dependencies": null
},
{
  "field_id": "barangay",
  "field_type": "dropdown",
  "label": "Barangay",
  "placeholder": "Select your barangay",
  "is_required": true,
  "validation_rules": [
    {
      "rule_type": "required",
      "error_message": "Barangay is required"
    }
  ],
  "ui_config": {
    "lov_config": {
      "lov_type": "dynamic",
      "endpoint": "/api/v1/lov/barangays",
      "value_field": "barangay_code",
      "label_field": "barangay_name",
      "dependencies": [
        {
          "field_id": "city",
          "param_name": "city_code",
          "required": true
        }
      ]
    }
  },
  "dependencies": [
    {
      "field_id": "city",
      "required": true,
      "action": "reset_on_change"
    }
  ]
}
```

**LOV Configuration Properties:**

- `lov_type`: `"static"` (loaded once) or `"dynamic"` (reloaded based on dependencies)
- `endpoint`: API endpoint to fetch LOV data
- `value_field`: Field name in response to use as value
- `label_field`: Field name in response to use as display label
- `dependencies`: Array of fields this LOV depends on
  - `field_id`: ID of the dependent field
  - `param_name`: Query parameter name to send to API
  - `required`: Whether the dependency must have a value before loading

**LOV Response Format:**

```json
{
  "success": true,
  "data": [
    {
      "city_code": "MNL",
      "city_name": "Manila"
    },
    {
      "city_code": "CBN",
      "city_name": "Cebu"
    }
  ]
}
```

**Cascading LOV Behavior:**

1. When `city` field changes, `barangay` field:
   - Resets to empty (due to `reset_on_change` dependency action)
   - Calls `/api/v1/lov/barangays?city_code={selected_city_code}`
   - Updates available options
   - Field becomes enabled once city is selected

#### Validation Rules

- `required` - Field must be filled
- `min_length` / `max_length` - String length constraints
- `min_value` / `max_value` - Numeric constraints
- `email` - Email format validation
- `regex` - Custom regex pattern
- `date_range` - Date within range
- `age` - Age calculation from date
- `custom_async` - Server-side validation endpoint
- `dedup_check` - Deduplication validation (checks for duplicate applications)

#### Step Configuration with Decline Scenarios

Steps can include decline scenarios that trigger after OTP validation:

```json
{
  "step_id": "basic_details",
  "step_order": 1,
  "step_name": "Basic Details",
  "step_description": "Please provide your basic information",
  "form_id": "basic_details_form",
  "is_required": true,
  "next_step_condition": null,
  "otp_validation": {
    "enabled": true,
    "trigger_field": "phone_number",
    "send_after": "form_completion",
    "delivery_method": "sms",
    "timeout_seconds": 300
  },
      "prefill_configuration": {
        "enabled": true,
        "check_after_otp": true,
        "sources": ["PRIME", "TU", "DEPO"],
        "source_hierarchy": ["PRIME", "TU", "DEPO"],
        "auto_select_by_priority": true,
        "show_preview": true,
        "prefill_mapping": {
          "PRIME": {
            "source_name": "Prime Credit System",
            "priority": 1,
            "fields_mapping": {
              "first_name": "personal_details.first_name",
              "last_name": "personal_details.last_name",
              "date_of_birth": "personal_details.dob",
              "email": "contact_info.email",
              "phone_number": "contact_info.phone",
              "city": "address.city",
              "barangay": "address.barangay"
            }
          },
          "TU": {
            "source_name": "TransUnion Credit Bureau",
            "priority": 2,
            "fields_mapping": {
              "first_name": "name.first",
              "last_name": "name.last",
              "date_of_birth": "personal_info.dob",
              "email": "contact.email",
              "phone_number": "contact.phone",
              "annual_income": "financial_info.annual_income",
              "employment_status": "employment.status"
            }
          },
          "DEPO": {
            "source_name": "Depository Account",
            "priority": 3,
            "fields_mapping": {
              "first_name": "customer_first_name",
              "last_name": "customer_last_name",
              "date_of_birth": "birth_date",
              "email": "email_address",
              "phone_number": "mobile_number",
              "address_line_1": "residential_address",
              "city": "city_code",
              "barangay": "barangay_code"
            }
          }
        }
      },
  "decline_scenarios": {
    "check_after_otp": true,
    "early_decline": {
      "enabled": true,
      "decline_reasons": [
        "age_requirement_not_met",
        "blacklist_check_failed",
        "credit_score_too_low"
      ],
      "action": "auto_decline",
      "redirect_to": "/applications/declined?type=early"
    },
    "hard_decline": {
      "enabled": true,
      "decline_reasons": [
        "identity_verification_failed",
        "fraud_detection_alert",
        "regulatory_compliance_issue"
      ],
      "action": "auto_decline",
      "redirect_to": "/applications/declined?type=hard"
    },
    "friendly_decline": {
      "enabled": true,
      "decline_reasons": [
        "insufficient_income",
        "credit_limit_exceeded",
        "risk_category_low"
      ],
      "action": "soft_decline",
      "allow_continuation": true,
      "warning_message": "Your application may be declined, but you can continue if you wish",
      "continue_button_text": "Continue Anyway"
    }
  },
  "deduplication_check": {
    "enabled": true,
    "check_fields": [
      "first_name",
      "last_name",
      "date_of_birth",
      "phone_number",
      "email"
    ],
    "check_after": "form_completion",
    "block_duplicate": true,
    "error_message": "An application with these details already exists"
  }
}
```

**Decline Scenario Types:**

1. **Early Decline**: Automatic decline after OTP validation for basic eligibility issues
   - Customer cannot continue application
   - Application is terminated immediately
   
2. **Hard Decline**: Automatic decline after OTP validation for serious issues (fraud, compliance)
   - Customer cannot continue application
   - Application is terminated immediately
   - May trigger additional security measures

3. **Friendly Decline**: Soft decline that allows customer to continue
   - Warning message displayed to customer
   - Customer chooses to continue or exit
   - Application can proceed but with flagged status

---

## 3. API Endpoints Overview

**For detailed API specifications, see DESIGN_BACKEND.md.**

The backend provides RESTful APIs for:

- **Product & Form Configuration**: Get product configurations and form definitions
- **QR Code Validation**: Validate QR codes and extract source information
- **Application Management**: Create, submit, and track applications
- **OTP Verification**: Send, verify, and manage OTP with retry logic
- **Deduplication**: Check for duplicate applications with backend-controlled redirection
- **Prefill**: Check availability and get prefill data from PRIME/TU/DEPO (priority-based auto-selection)
- **LOV (List of Values)**: Get dropdown options with dependency support
- **Status Inquiry**: Search and view application status with OTP verification
- **Loan Calculation**: Calculate loan details (for Personal Loan)
- **eKYC**: Initiate and verify eKYC (TODO: mocked for development)
- **Document Upload**: Upload income documents
- **Admin/LOV Management**: Manage LOV data via seeder system


---

## 4. Frontend Architecture Overview

**For detailed frontend specifications, see DESIGN_FRONTEND.md.**

The frontend is built with Flutter, using:
- **BLoC (Business Logic Component)**: For state management
- **go_router**: For declarative routing
- **Dynamic Widgets**: Render forms and fields based on backend configuration

### Key Components

- **ProductBloc**: Manages product selection and QR code scanning
- **ApplicationBloc**: Manages application flow, form state, OTP, prefill, and decline scenarios
- **StatusBloc**: Manages status inquiry and application status tracking
- **DynamicForm & DynamicField**: Render forms and fields based on configuration
- **QRScannerScreen**: QR code scanning interface
- **Status Inquiry Screens**: Search and display application status

**For detailed component specifications, BLoC states/events, and routing configuration, see DESIGN_FRONTEND.md.**

---

## 5. Flow Design

### Application Flow Sequence

1. **Product Selection / QR Code Scanning**
   - **Option 1: Direct Product Selection**
     - User sees list of available products
     - User selects a product
     - Application source defaults to "DIGITAL"
     - Frontend calls `GET /api/v1/products/{product_id}/configuration`
     - BLoC stores product configuration
     - Navigate to `/products/{productId}/application`
   
   - **Option 2: QR Code Scanning**
     - User scans QR code from branch or direct sales
     - Frontend validates QR code: `POST /api/v1/qr-codes/validate`
     - QR code contains: product_id, source_type (QR_CODE_BRANCH or QR_CODE_DIRECT_SALES), and metadata
     - Backend validates QR code and returns:
       - Product information
       - Application source (QR_CODE_BRANCH or QR_CODE_DIRECT_SALES)
       - Source metadata (branch_id or sales_agent_id)
     - Frontend calls `GET /api/v1/products/{product_id}/configuration`
     - BLoC stores product configuration and application source
     - Navigate to `/products/{productId}/application?source={application_source}&metadata={source_metadata}`

2. **Application Initialization**
   - ApplicationBloc initializes with:
     - Product configuration
     - Application source (default: "DIGITAL", or from QR code/params)
     - Source metadata (if applicable)
   - Loads first step
   - Navigate to `/products/{productId}/application/step/0`

3. **Step Navigation with LOV and Dedup**
   - User fills form fields
   - **LOV Handling**: If field has dependencies, watch dependent fields
     - When `city` changes, reset `barangay` and fetch new options
     - Call `GET /api/v1/lov/barangays?city_code={selected_city}`
     - Update dropdown options dynamically
   - **Deduplication Check**: If step has `deduplication_check.enabled`
     - After form completion (before "Next"), call `POST /api/v1/applications/check-dedup`
     - If duplicate found and `block_duplicate: true`, show error and prevent progression
     - If duplicate found but not blocking, show warning
   - Field updates trigger `UpdateFormField` event
   - Real-time validation (client-side)
   - User clicks "Next"
   - `ValidateCurrentStep` event
   - If step has OTP validation, proceed to OTP flow
   - If valid: `GoToNextStep` → Navigate to next step
   - If invalid: Show validation errors

4. **OTP Validation Flow (for steps with `otp_validation.enabled`)**
   - After form validation passes
   - Call `POST /api/v1/applications/{application_id}/otp/send`
   - Navigate to `/products/{productId}/application/otp-verify`
   - Display OTP input screen
   - User enters OTP code
   - Call `POST /api/v1/applications/{application_id}/otp/verify`
   - Backend checks decline scenarios:
     - **Early Decline**: If triggered, redirect to `/applications/declined?type=early`
     - **Hard Decline**: If triggered, redirect to `/applications/declined?type=hard`
     - **Friendly Decline**: Show warning dialog with option to continue
       - If user chooses "Continue Anyway", proceed to next step
       - If user chooses "Exit", redirect to declined screen
     - **No Decline**: Proceed to next step

5. **Conditional Steps**
   - Before loading next step, check `next_step_condition`
   - Evaluate condition against collected form data
   - Skip step if condition not met
   - Continue to next applicable step

6. **Review & Submit**
   - Navigate to `/products/{productId}/application/review`
   - Display all collected data grouped by steps
   - Show any friendly decline warnings if applicable
   - User confirms and submits
   - `SubmitApplication` event
   - Navigate to `/applications/{applicationId}/status`

7. **Status Tracking / Status Inquiry**
   - Display application status
   - Show timeline/progress
   - If declined, show decline reason and next steps
   - See detailed Status Inquiry Flow below

### Detailed Flow Diagrams

#### QR Code Validation and Application Source Flow

```
[Application Entry Point]
    ↓
    ├─── Direct Product Selection ──→ [Select Product]
    │                                    ↓
    │                               [Application Source: "DIGITAL"]
    │                                    ↓
    │                               [Navigate to Application Flow]
    │
    └─── QR Code Scan ──→ [Open QR Scanner Screen]
                          ↓
                     [User Scans QR Code]
                          ↓
                     [Extract QR Code Data]
                          ↓
                     [POST /api/v1/qr-codes/validate]
                          ↓
                     [QR Code Valid?]
                          ↓
                     ├─── Invalid ──→ [Show Error Message]
                     │                 [Allow Retry or Manual Selection]
                     │
                     └─── Valid ──→ [QR Code Contains:]
                                   ├─── product_id
                                   ├─── source_type (QR_CODE_BRANCH or QR_CODE_DIRECT_SALES)
                                   └─── metadata (branch_id or sales_agent_id)
                                   ↓
                              [Backend Returns:]
                              ├─── qr_code_id
                              ├─── product_id
                              ├─── application_source
                              └─── source_metadata
                              ↓
                              [Navigate to Application Flow with Source]
                              [application_source: QR_CODE_BRANCH/QR_CODE_DIRECT_SALES]
                              [source_metadata: {branch_id or sales_agent_id}]
                              ↓
                         [Application Initialization]
                         [Store application_source and source_metadata]
                         ↓
                         [Continue Application Flow]
```

#### Basic Details Entry with OTP and Decline Scenarios

```
[Basic Details Form]
    ↓
[User Fills Form]
    ↓
[User Clicks Next]
    ↓
[Validate Form] ────❌ Invalid ──→ [Show Validation Errors]
    ↓ ✅ Valid
[Check Deduplication]
    ↓
[Duplicate Found?] ────✅ Yes ──→ [Show Error: "Application Already Exists"]
    ↓ ❌ No
[Send OTP]
    ↓
[OTP Verification Screen]
    ↓
[User Enters OTP]
    ↓
[Verify OTP + Check Decline Scenarios]
    ↓
    ├─── Early Decline ──→ [Redirect to Declined Screen (Type: Early)]
    ├─── Hard Decline ──→ [Redirect to Declined Screen (Type: Hard)]
    ├─── Friendly Decline ──→ [Show Warning Dialog]
    │                        ├─── Continue Anyway ──→ [Check Prefill Availability]
    │                        └─── Exit ──→ [Redirect to Declined Screen]
    └─── No Decline ──→ [Check Prefill Availability]
                         ↓
                    [Prefill Available?]
                         ↓
                    ├─── Yes ──→ [Auto-Select Source by Priority]
                    │            [Hierarchy: PRIME > TU > DEPO]
                    │            ↓
                    │       [Get Prefill Data from Selected Source]
                    │            ↓
                    │       [Show Prefill Preview Dialog]
                    │            ├─── Fields that will be filled
                    │            ├─── Source information (PRIME/TU/DEPO)
                    │            └─── Fields that will override existing data
                    │            ↓
                    │       [User Confirms or Skips]
                    │            ↓
                    │       ├─── Confirm ──→ [Apply Prefill to Form]
                    │       │                  ↓
                    │       │             [Next Step]
                    │       │
                    │       └─── Skip ──→ [Next Step]
                    │
                    └─── No ──→ [Next Step]
```

#### LOV Cascading Dropdown Flow

```
[City Dropdown]
    ↓
[User Selects City: "Manila"]
    ↓
[Reset Barangay Field]
    ↓
[Fetch LOV: GET /api/v1/lov/barangays?city_code=MNL]
    ↓
[Update Barangay Dropdown Options]
    ↓
[Enable Barangay Field]
    ↓
[User Selects Barangay]
```

#### Deduplication Check Flow

```
[Form Completed]
    ↓
[Extract Check Fields: first_name, last_name, dob, phone, email]
    ↓
[POST /api/v1/applications/check-dedup]
    ↓
[Backend Checks Database]
    ↓
    ├─── Duplicate Found + block_duplicate: true ──→ [Show Error, Block Progression]
    ├─── Duplicate Found + block_duplicate: false ──→ [Show Warning, Allow Progression]
    └─── No Duplicate ──→ [Continue to Next Step]
```

#### Prefill Flow (Priority-Based Auto-Selection)

```
[After OTP Verification - No Decline]
    ↓
[Check Prefill Availability]
    ↓
[POST /api/v1/applications/{application_id}/prefill/check]
    ↓
[Backend Queries PRIME, TU, DEPO (in priority order)]
    ↓
[Prefill Sources Found?]
    ↓
    ├─── Yes ──→ [Backend Auto-Selects Source by Priority]
    │            [Priority Hierarchy: PRIME (1) > TU (2) > DEPO (3)]
    │            [Select first available source in hierarchy]
    │            ↓
    │       [Example: If PRIME available → Select PRIME]
    │       [Example: If PRIME not available, TU available → Select TU]
    │       [Example: If only DEPO available → Select DEPO]
    │            ↓
    │       [POST /api/v1/applications/{application_id}/prefill/get]
    │       [Request: { "selected_source": "PRIME" }]
    │            ↓
    │       [GET Prefill Data from Selected Source]
    │            ↓
    │       [Show Prefill Preview Dialog]
    │            ├─── Source: PRIME (Prime Credit System)
    │            ├─── Fields that will be filled (list)
    │            ├─── Fields that will override existing data
    │            └─── Total fields to be prefilled
    │            ↓
    │       [User Action]
    │            ↓
    │       ├─── "Use Prefill Data" ──→ [Apply Prefill to Form Fields]
    │       │                             ↓
    │       │                        [Update Form State]
    │       │                             ↓
    │       │                        [Next Step]
    │       │
    │       └─── "Skip Prefill" ──→ [Next Step]
    │
    └─── No ──→ [Next Step]
```

#### Status Inquiry Flow

```
[User Wants to Check Application Status]
    ↓
[Navigate to Status Inquiry Screen]
    ↓
[Search Application]
    ├─── By Application ID ──→ [Enter Application ID]
    ├─── By Phone Number ──→ [Enter Phone Number]
    ├─── By Email ──→ [Enter Email]
    └─── By Reference Number ──→ [Enter Reference Number]
    ↓
[POST /api/v1/applications/search]
    ↓
[Applications Found?]
    ↓
    ├─── Multiple Applications Found ──→ [Show List of Applications]
    │                                     [User Selects Application]
    │                                     ↓
    │
    └─── Single Application Found ──→ [Proceed to Status Verification]
    ↓
[OTP Verification Required?]
    ↓
    ├─── Yes ──→ [POST /api/v1/applications/{application_id}/status-inquiry/initiate]
    │            ↓
    │       [Send OTP to Phone/Email]
    │            ↓
    │       [User Enters OTP]
    │            ↓
    │       [POST /api/v1/applications/{application_id}/status-inquiry/verify]
    │            ↓
    │       [OTP Verified]
    │            ↓
    │
    └─── No ──→ [Proceed to Status Display]
    ↓
[GET /api/v1/applications/{application_id}/status]
    ↓
[Display Application Status Screen]
    ├─── Application Details (ID, Product, Reference Number)
    ├─── Current Status
    ├─── Status Timeline/Progress
    ├─── Documents Status
    ├─── Next Actions
    └─── Contact Information for Inquiries
    ↓
[Status-Based Actions]
    ├─── Under Review ──→ Show estimated review time
    ├─── Additional Documents Required ──→ Show upload button
    ├─── Approved ──→ Show approval details and next steps
    ├─── Declined ──→ Show decline reason and appeal options
    ├─── Pending OTP/Verification ──→ Show resend OTP option
    └─── Completed ──→ Show account details or card information
```

**Status Inquiry Entry Points:**
1. **After Application Submission**: Automatic redirect to status screen
2. **From Dedup Check**: If duplicate complete application found, redirect to status inquiry
3. **Direct Access**: User navigates to status inquiry screen manually
4. **Email/SMS Link**: Link sent to user with application reference

**Status Types:**
- `submitted` - Application submitted successfully
- `under_review` - Application is being reviewed
- `additional_documents_required` - More documents needed
- `pending_verification` - Waiting for verification (eKYC, etc.)
- `approved` - Application approved
- `declined` - Application declined
- `cancelled` - Application cancelled by user
- `completed` - Application process completed
- `on_hold` - Application on hold (pending additional info)

---

### Application Source Tracking

#### Purpose
Track the origin/source of each application for analytics, commission tracking, and business intelligence.

#### Application Sources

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

#### QR Code Format

QR codes contain encoded application data in URL format:

```
https://bank.com/apply?product={product_id}&source=qr&type={branch|direct_sales}&code={qr_code_id}&branch_id={branch_id}&agent_id={agent_id}
```

**Example QR Code URLs:**
- Branch QR: `https://bank.com/apply?product=credit_card_001&source=qr&type=branch&code=qr_abc123&branch_id=branch_001`
- Direct Sales QR: `https://bank.com/apply?product=credit_card_001&source=qr&type=direct_sales&code=qr_xyz789&agent_id=agent_456`

#### QR Code Validation

1. Frontend scans QR code and extracts data
2. Frontend sends QR code data to backend for validation
3. Backend validates:
   - QR code exists and is active
   - QR code has not expired
   - QR code has remaining uses (if limited)
   - Product is still available
   - Branch/sales agent is valid (if applicable)
4. Backend returns validated product and source information
5. Frontend initializes application with validated source

#### Implementation Notes

- **Default Source**: If no source is specified, default to "DIGITAL"
- **Source Persistence**: Source and metadata stored with application and included in submission payload
- **QR Code Metadata**: QR codes can encode branch or sales agent information for commission/attribution tracking
- **Source Validation**: Backend validates source metadata (branch exists, agent exists, etc.) before accepting application

---

### Essential LOV (List of Values) for Bank Applications

#### Personal Information LOVs

Common LOV types used in personal information forms:

- **Marital Status**: Single, Married, Divorced, Widowed, Separated
- **Citizenship**: Filipino (default), American, Chinese, Japanese, Korean, Other
- **Gender**: Male, Female, Prefer not to say
- **Educational Attainment**: Elementary, High School, Vocational, Bachelor's Degree, Master's Degree, Doctorate
- **Valid ID Type**: SSS ID, PhilHealth ID, Passport, Driver's License, Postal ID, PRC ID, TIN ID, National ID, Voter's ID
- **Region**: All Philippine regions (NCR, CAR, Region I-XIII, etc.)
- **City**: Dynamic LOV - depends on selected region
- **Barangay**: Dynamic LOV - depends on selected city

#### Employment Information LOVs

Common LOV types used in employment information forms:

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

### LOV Seeder System

**For detailed LOV seeder specifications, see DESIGN_BACKEND.md.**

The system includes a comprehensive LOV (List of Values) seeder and generator system for managing static and dynamic LOV data, including CLI tools and admin APIs.

**For detailed UI component specifications and code examples, see DESIGN_FRONTEND.md.**

---

## 7. Benefits of This Design

1. **Scalability**: Add new products by adding configuration, no code changes
2. **Maintainability**: Validation rules and forms managed in backend
3. **Consistency**: All products follow same flow and validation patterns
4. **Flexibility**: Conditional steps allow product-specific flows
5. **Testability**: Clear separation of concerns, easy to unit test
6. **User Experience**: Unified interface across all products

---

## 8. Implementation Phases

### Phase 1: Core Infrastructure
- Set up Flutter project with BLoC and go_router
- Create data models (Product, Step, Form, Field, ValidationRule)
- Set up basic API service layer

### Phase 2: Dynamic Form Rendering
- Implement DynamicField widget for basic field types
- Implement validation engine
- Create DynamicForm widget

### Phase 3: Application Flow
- Implement ApplicationBloc
- Create step navigation logic
- Implement conditional step evaluation

### Phase 4: Backend Integration
- Set up Flask API
- Implement product configuration endpoints
- Implement validation endpoints

### Phase 5: Advanced Features
- Implement LOV (List of Values) with cascading dependencies
- Implement OTP verification flow
- Implement decline scenarios (Early, Hard, Friendly)
- Implement deduplication checks
- Implement prefill from external sources (DEPO, TU, PRIME)
- Add decline warning dialogs and screens
- Add prefill selection and preview screens

### Phase 6: Polish
- Add loading states
- Error handling
- Form data persistence (local storage)
- Review screen
- Status tracking
- User experience refinements

---

## 9. Example Product Configuration

### Credit Card Product
- Step 1: Basic Details (required)
  - OTP validation: enabled
  - Prefill configuration: enabled (sources: DEPO, TU, PRIME)
  - Deduplication check: enabled
  - Decline scenarios: Early, Hard, Friendly
  - Fields: first_name, last_name, date_of_birth, email, phone_number, city, barangay
- Step 2: Employment Information (required)
- Step 3: Financial Information (required)
- Step 4: Additional Documents (conditional - if self-employed)
- Step 5: Review & Submit (required)

### Car Loan Product
- Step 1: Personal Information (required)
- Step 2: Vehicle Information (required)
- Step 3: Employment Information (required)
- Step 4: Financial Information (required)
- Step 5: Insurance Information (required)
- Step 6: Review & Submit (required)

Both products share steps but with different field configurations per form.

---

## 10. Enhanced Features Summary

### 10.1 List of Values (LOV) with Cascading Dependencies

**Purpose**: Enable dropdown fields with dynamic options that depend on other field values.

**Example Use Case**: City → Barangay selection
- User selects City first
- Barangay dropdown is disabled/reset until City is selected
- Backend provides filtered Barangay options based on selected City
- Barangay options reload when City changes

**Key Components**:
- `lov_config` in field `ui_config`
- `dependencies` array defining dependent fields
- `LovService` for fetching options from backend
- `LovDropdown` widget for rendering cascading dropdowns

**Backend Endpoint**:
```
GET /api/v1/lov/{lov_name}?{dependency_params}
```

### 10.2 OTP Validation Flow

**Purpose**: Verify customer identity and basic information before proceeding with application.

**Flow**:
1. User completes basic details form
2. System sends OTP to phone number
3. User enters OTP code
4. System verifies OTP and performs decline scenario checks
5. Based on results, proceed or redirect to decline screen

**Configuration**: Defined in step configuration under `otp_validation`

**Backend Endpoints**:
- `POST /api/v1/applications/{application_id}/otp/send`
- `POST /api/v1/applications/{application_id}/otp/verify`

### 10.3 Decline Scenarios

**Purpose**: Automatically decline applications based on various risk and eligibility criteria after OTP validation.

#### Early Decline
- **Trigger**: Basic eligibility issues (age, blacklist, credit score)
- **Action**: Automatic termination, redirect to declined screen
- **User Experience**: Cannot continue application
- **Use Case**: Filter out ineligible applicants early in the process

#### Hard Decline
- **Trigger**: Serious issues (fraud, identity verification failure, regulatory compliance)
- **Action**: Automatic termination, redirect to declined screen
- **User Experience**: Cannot continue application
- **Use Case**: Security and compliance enforcement

#### Friendly Decline
- **Trigger**: Soft eligibility issues (insufficient income, credit limit exceeded, low risk category)
- **Action**: Show warning message with option to continue
- **User Experience**: User chooses to continue or exit
- **Use Case**: Warn users about potential rejection but allow them to proceed if they wish

**Configuration**: Defined in step configuration under `decline_scenarios`

### 10.4 Deduplication (DEDUP)

**Purpose**: Prevent duplicate applications from the same customer.

**Flow**:
1. After user completes basic details form
2. Extract key identifying fields (name, DOB, phone, email)
3. Check against existing applications in database
4. If duplicate found:
   - Block progression if `block_duplicate: true`
   - Show warning if `block_duplicate: false`
5. If no duplicate, continue to next step

**Configuration**: Defined in step configuration under `deduplication_check`

**Backend Endpoint**:
```
POST /api/v1/applications/check-dedup
```

**Check Fields**: Configurable list of fields to use for duplicate detection

### 10.5 Prefill from External Sources (Priority-Based Selection)

**Purpose**: Automatically populate form fields with existing customer data from PRIME, TU (TransUnion), and DEPO systems after OTP verification. Source is automatically selected based on priority hierarchy.

**Priority Hierarchy**:
1. **PRIME** (Priority 1 - Highest) - Prime Credit System
2. **TU** (Priority 2) - TransUnion Credit Bureau
3. **DEPO** (Priority 3 - Lowest) - Depository Account system

**Flow**:
1. After OTP verification (and no decline scenarios triggered)
2. Backend checks for customer data in PRIME, TU, and DEPO sources (in priority order)
3. Backend automatically selects the first available source based on hierarchy:
   - If PRIME is available → Select PRIME
   - If PRIME not available but TU is available → Select TU
   - If only DEPO is available → Select DEPO
4. Get prefill data from the selected source only (single source, no merging)
5. Show preview dialog with:
   - Selected source information (PRIME/TU/DEPO)
   - Fields that will be filled
   - Fields that will override existing data
6. User chooses to accept or skip prefill
7. If accepted, data is applied to form
8. Continue to next step

**Features**:
- **Automatic source selection** based on priority hierarchy (PRIME > TU > DEPO)
- **Single source only** - no merging of multiple sources
- Configurable field mapping per source
- Preview before applying
- User choice to accept or skip (cannot choose different source)

**Configuration**: Defined in step configuration under `prefill_configuration`
- `source_hierarchy`: ["PRIME", "TU", "DEPO"] - defines priority order
- `auto_select_by_priority`: true - enables automatic selection

**Backend Endpoints**:
- `POST /api/v1/applications/{application_id}/prefill/check` - Check availability and auto-select source
- `POST /api/v1/applications/{application_id}/prefill/get` - Get prefill data from selected source

**Field Mapping**: Each source defines how its data maps to form fields
- Example: PRIME's `personal_details.first_name` → form's `first_name`
- Example: TU's `name.first` → form's `first_name`
- Example: DEPO's `customer_first_name` → form's `first_name`

**Selection Logic**:
- System checks sources in priority order: PRIME → TU → DEPO
- First source with available data is automatically selected
- Only data from the selected source is retrieved and applied
- User cannot manually choose a different source

### 10.6 Integration Points

All enhanced features work together:

```
[Application Entry]
    ├─── QR Code Scan ──→ [Validate QR] ──→ [Set Source: QR_CODE_BRANCH/QR_CODE_DIRECT_SALES]
    └─── Direct Selection ──→ [Set Source: DIGITAL (default)]
    ↓
[Product Selection / Initialization]
    [application_source stored]
    ↓
Basic Details Form
    ↓
[DEDUP Check] ──→ Block if duplicate
    ↓
[OTP Send] ──→ SMS/Email OTP
    ↓
[OTP Verify] ──→ Validate code
    ↓
[Decline Scenarios Check]
    ├─── Early Decline ──→ Terminate
    ├─── Hard Decline ──→ Terminate
    ├─── Friendly Decline ──→ Show Warning + Continue Option
    └─── No Decline ──→ [Check Prefill Availability]
                         ↓
                    [Prefill Available?]
                         ↓
                    ├─── Yes ──→ [Auto-Select Source by Priority (PRIME > TU > DEPO)]
                                 ↓
                            [Show Prefill Preview] ──→ [User Accepts/Skips]
                                                         ↓
                                                    [Apply Data (if accepted)] ──→ Next Step
    └─── No ──→ Next Step
    ...
    ↓
[Submit Application]
    [Include application_source and source_metadata in payload]
```

### 10.7 Status Inquiry Flow

**Purpose**: Allow users to check the status of their submitted applications at any time.

**Features**:
- Search applications by multiple criteria (Application ID, Phone Number, Email, Reference Number)
- OTP verification for security when viewing status details
- Real-time status updates with timeline/progress tracking
- Document status tracking
- Next actions and estimated completion times
- Support for multiple applications per user

**Flow**:
1. User navigates to Status Inquiry screen
2. User searches by Application ID, Phone Number, Email, or Reference Number
3. Backend returns matching applications
4. If multiple found, user selects which application to view
5. If OTP verification required, user receives and verifies OTP
6. Application status details displayed with:
   - Current status and progress percentage
   - Status timeline with history
   - Document upload/verification status
   - Next actions and estimated timeframes
   - Contact information for inquiries

**Status Types**:
- `submitted` - Application submitted successfully
- `under_review` - Application is being reviewed
- `additional_documents_required` - More documents needed
- `pending_verification` - Waiting for verification (eKYC, etc.)
- `approved` - Application approved
- `declined` - Application declined (with reason)
- `cancelled` - Application cancelled by user
- `completed` - Application process completed
- `on_hold` - Application on hold (pending additional info)

**Entry Points**:
1. After application submission (automatic redirect)
2. From dedup check (if duplicate complete application found)
3. Direct navigation to status inquiry screen
4. Email/SMS link with application reference

**Backend Endpoints**:
- `POST /api/v1/applications/search` - Search applications
- `GET /api/v1/applications/{application_id}/status` - Get status details
- `POST /api/v1/applications/{application_id}/status-inquiry/initiate` - Initiate OTP verification
- `POST /api/v1/applications/{application_id}/status-inquiry/verify` - Verify OTP and get status

**Configuration**: Status inquiry can be accessed independently or as part of the application flow.

### 10.8 QR Code Validation and Application Source Tracking

**Purpose**: Enable applications to be initiated via QR codes (from branches or direct sales) and track the source/origin of each application for business intelligence and commission tracking.

**Features**:
- QR code scanning in frontend
- QR code validation on backend
- Automatic application source attribution
- Support for branch and direct sales QR codes
- Default source fallback (DIGITAL)
- Source metadata tracking (branch_id, sales_agent_id, ad_campaign_id)

**Application Sources**:
1. **DIGITAL** (default) - Direct application
2. **BRANCH** - Physical branch application
3. **DIRECT_SALES** - Sales agent application
4. **ADS** - Advertisement campaign
5. **QR_CODE_BRANCH** - QR code from branch
6. **QR_CODE_DIRECT_SALES** - QR code from sales agent

**Flow**:
1. User scans QR code OR selects product directly
2. If QR code: Frontend validates QR code with backend
3. Backend returns validated product and source information
4. Application initialized with source and metadata
5. Source stored throughout application flow
6. Source included in final submission payload

**QR Code Format**:
- URL-based encoding: `https://bank.com/apply?product={id}&source=qr&type={branch|direct_sales}&code={qr_id}&{metadata}`
- Contains product_id, source_type, and metadata (branch_id or sales_agent_id)

**Backend Endpoints**:
- `POST /api/v1/qr-codes/validate` - Validate QR code and extract source information
- `GET /api/v1/products/{product_id}/sources` - Get available source configurations

**Configuration**: Source tracking is automatic. Default source is "DIGITAL" if not specified via QR code or URL parameters.

### 10.9 Data Flow Example

**Step Configuration with All Features**:
```json
{
  "step_id": "basic_details",
  "otp_validation": { "enabled": true },
      "prefill_configuration": {
        "enabled": true,
        "check_after_otp": true,
        "sources": ["PRIME", "TU", "DEPO"],
        "source_hierarchy": ["PRIME", "TU", "DEPO"],
        "auto_select_by_priority": true,
        "show_preview": true
      },
  "decline_scenarios": {
    "early_decline": { "enabled": true },
    "hard_decline": { "enabled": true },
    "friendly_decline": { "enabled": true }
  },
  "deduplication_check": { "enabled": true }
}
```

**Form with LOV Dependencies**:
```json
{
  "fields": [
    { "field_id": "city", "field_type": "dropdown", "lov_config": {...} },
    { 
      "field_id": "barangay", 
      "field_type": "dropdown", 
      "dependencies": [{"field_id": "city"}],
      "lov_config": {
        "dependencies": [{"field_id": "city", "param_name": "city_code"}]
      }
    }
  ]
}
```

---

## 11. Next Steps

1. Review and approve this design
2. Set up project structure
3. Implement Phase 1 (Core Infrastructure)
4. Iterate and refine

