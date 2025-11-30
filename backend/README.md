# Backend - Flask API

## Quick Start

### Option 1: Use the Startup Script (Recommended)

**Mac/Linux:**
```bash
./start.sh
```

**Windows:**
```bash
start.bat
```

### Option 2: Manual Setup

1. Create virtual environment:
```bash
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

3. Create `.env` file from `.env.example`:
```bash
cp .env.example .env
```

4. Run the server:
```bash
python run.py
```

The API will be available at `http://localhost:5000` (port 5000 is required)

**Important - macOS AirPlay Receiver:**
If you get "Port already in use" or "Access denied", macOS AirPlay Receiver is using port 5000. 

**To fix this (choose one):**

1. **Quick Fix** - Run the disable script (requires admin password):
   ```bash
   ./disable_airplay.sh
   ```

2. **Manual Fix** - Disable in System Settings:
   - System Settings > General > AirDrop & Handoff > AirPlay Receiver (Off)
   - Then restart your terminal/computer

3. **Temporary Fix** - Kill AirPlay process:
   ```bash
   ./stop_airplay.sh
   ```
   Note: AirPlay may restart automatically

**Swagger Documentation:**
- Swagger UI: `http://localhost:5000/api/docs/` (or `http://localhost:5001/api/docs/` if port changed)
- OpenAPI JSON: `http://localhost:5000/api/docs/swagger.json`

## API Endpoints

### Products
- `GET /api/v1/products` - Get all products
- `GET /api/v1/products/<product_id>/configuration` - Get product configuration

### Forms

#### How to Get Form Configurations

**Option 1: By Step ID (Recommended)**
- `GET /api/v1/forms/step/<step_id>` - Get form configuration by step ID
  - Automatically generates forms for supported step types
  - Example: `GET /api/v1/forms/step/basic_details`
  - Example: `GET /api/v1/forms/step/personal_info`

**Option 2: By Form ID**
- `GET /api/v1/forms/<form_id>` - Get form configuration by form ID
  - Form IDs are auto-generated as `{step_id}_form`
  - Example: `GET /api/v1/forms/basic_details_form`
  - Example: `GET /api/v1/forms/personal_info_form`

**How to Get form_id:**
1. First, get the product configuration:
   ```
   GET /api/v1/products/{product_id}/configuration
   ```
2. In the response, check the `steps` array
3. Each step that has a form will have a `form_id` field
4. Use that `form_id` with the forms endpoint

**Example Workflow:**
```bash
# 1. Get product configuration
curl http://localhost:5000/api/v1/products/credit_card_001/configuration

# Response includes steps with form_id:
# {
#   "steps": [
#     {
#       "step_id": "basic_details",
#       "step_name": "Basic Details Entry",
#       "form_id": "basic_details_form",
#       ...
#     }
#   ]
# }

# 2. Get form configuration using step_id (easier)
curl http://localhost:5000/api/v1/forms/step/basic_details

# 3. Or get form configuration using form_id
curl http://localhost:5000/api/v1/forms/basic_details_form
```

**Supported Step Types (Auto-generated forms):**
- `terms_conditions` - Terms and conditions acceptance checkbox
- `basic_details` - Basic information (first name, last name, DOB, phone, email)
- `personal_info` - Comprehensive personal information with address and LOV fields
- `employment_info` - Employment information (status, type, company, income)
- `additional_info` - Additional information/notes textarea
- `ekyc` - eKYC verification with ID type and document upload
- `upload_documents` - Document upload form
- `loan_calculator` - Loan calculator form (for loan products)

**Steps without forms:**
- `product_selection` - No form needed (product already selected)
- `review` - No form (review step)
- `status` - No form (status display step)

### QR Codes
- `POST /api/v1/qr-codes/validate` - Validate QR code

### LOV (List of Values)
- `GET /api/v1/lov/<lov_name>` - Get LOV by name
  - Query parameters for dependencies (e.g., `?region_code=NCR` for cities, `?city_code=MNL` for barangays)

**Available LOVs:**
- Personal Information: `marital_status`, `citizenship`, `gender`, `educational_attainment`, `valid_id_type`, `regions`, `cities`, `barangays`
- Employment Information: `employment_status`, `employment_type`, `industry`, `occupation`, `business_type`, `years_in_employment`
- Loan Information: `loan_purpose`, `loan_tenor` (dynamic, depends on loan_amount and loan_purpose)

### Applications
- `POST /api/v1/products/<product_id>/applications` - Submit application
  - Request body: `{ "step_data": {...}, "application_source": "DIGITAL", "source_metadata": {...} }`

## Form Auto-Generation

Forms are automatically generated based on step configurations. The system:

1. **Auto-assigns form_id**: When getting product configuration, each step that needs a form automatically gets a `form_id` (format: `{step_id}_form`)

2. **Auto-generates form structure**: Forms are generated with appropriate fields, validation rules, and LOV configurations based on step type

3. **Manual override**: Manually defined forms in `FormsService.FORMS` take precedence over auto-generated forms

4. **Field types supported**:
   - `text` - Standard text input
   - `email` - Email input with validation
   - `phone` - Phone number input
   - `number` - Numeric input
   - `date` - Date picker
   - `dropdown` - Dropdown with LOV support (static or dynamic/cascading)
   - `radio` - Radio button group with LOV support
   - `checkbox` - Checkbox field
   - `textarea` - Multi-line text
   - `file_upload` - File upload (for documents/images)

5. **Validation rules**: Auto-generated forms include appropriate validation rules (required, min/max length, email format, age validation, etc.)

6. **LOV integration**: Forms automatically use LOV endpoints for dropdown/radio fields where applicable

## Troubleshooting

### Port Conflicts
If port 5000 is in use (often by macOS AirPlay Receiver):
- See the "Important - macOS AirPlay Receiver" section above
- The startup script automatically handles this

### Form Not Found
- Check that the step_id is correct
- Verify the step requires a form (some steps like `product_selection`, `review`, `status` don't have forms)
- Check Swagger docs for supported step types

### CORS Issues
- CORS is configured to allow all origins in development
- If issues persist, check the CORS configuration in `app/__init__.py`
