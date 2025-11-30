# Declarative Bank Application

A declarative programming approach for a bank application that handles multiple financial products (Credit Card, Car Loan, Personal Loan, House Loan) with a unified, configurable application flow.

## Project Structure

```
declarative_poc/
├── backend/          # Flask backend API
├── frontend/         # Flutter frontend application
├── start.sh          # Startup script (Mac/Linux)
├── start.bat         # Startup script (Windows)
└── DESIGN*.md       # Design documentation
```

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

This script will:
- Set up Python virtual environment
- Install backend dependencies
- Start Flask backend server
- Install Flutter dependencies
- Start Flutter frontend

### Option 2: Manual Setup

#### Backend Setup

1. Navigate to backend directory:
```bash
cd backend
```

2. Create virtual environment:
```bash
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

4. Create `.env` file:
```bash
cp .env.example .env
```

5. Run the server:
```bash
python run.py
```

The API will be available at `http://localhost:5000`

#### Frontend Setup

1. Navigate to frontend directory:
```bash
cd frontend
```

2. Install dependencies:
```bash
flutter pub get
```

3. Update API base URL in `lib/core/constants/api_constants.dart` if needed:
```dart
static const String baseUrl = 'http://localhost:5000/api/v1';
```

4. Run the app:
```bash
flutter run
```

## API Endpoints

### Products
- `GET /api/v1/products` - Get all products
- `GET /api/v1/products/<product_id>/configuration` - Get product configuration

### QR Codes
- `POST /api/v1/qr-codes/validate` - Validate QR code

### LOV (List of Values)
- `GET /api/v1/lov/<lov_name>` - Get LOV by name
  - Query parameters for dependencies (e.g., `?region_code=NCR` for cities, `?city_code=MNL` for barangays)

**Available LOVs:**
- Personal Information:
  - `marital_status` - Marital status options
  - `citizenship` - Citizenship options
  - `gender` - Gender options
  - `educational_attainment` - Educational attainment levels
  - `valid_id_type` - Valid ID types
  - `regions` - Philippine regions
  - `cities` - Cities (requires `region_code` parameter)
  - `barangays` - Barangays (requires `city_code` parameter)

- Employment Information:
  - `employment_status` - Employment status options
  - `employment_type` - Employment type options
  - `industry` - Industry options
  - `occupation` - Occupation options
  - `business_type` - Business type options
  - `years_in_employment` - Years in employment ranges

- Loan Information:
  - `loan_purpose` - Loan purpose options
  - `loan_tenor` - Loan tenor options

**Example LOV Requests:**
```bash
# Get marital status options
curl http://localhost:5000/api/v1/lov/marital_status

# Get cities for a region
curl http://localhost:5000/api/v1/lov/cities?region_code=NCR

# Get barangays for a city
curl http://localhost:5000/api/v1/lov/barangays?city_code=MNL
```

## Testing the Connection

1. Start the backend server:
```bash
cd backend
python run.py
```

2. Test backend API:
```bash
# Get products
curl http://localhost:5000/api/v1/products

# Get LOV
curl http://localhost:5000/api/v1/lov/marital_status
```

3. Run the Flutter app:
```bash
cd frontend
flutter run
```

The frontend should display the list of products fetched from the backend.

## Architecture

### Backend
- Flask REST API
- Clean architecture with service layer
- CORS enabled for frontend connection
- LOV service with static and dynamic data support

### Frontend
- Flutter with Clean Architecture
- BLoC pattern for state management
- go_router for navigation
- DTOs for presentation layer

## Documentation

See the design documents:
- `DESIGN.md` - High-level overview
- `DESIGN_BACKEND.md` - Backend design details
- `DESIGN_FRONTEND.md` - Frontend design details
