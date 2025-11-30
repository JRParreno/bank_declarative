# Troubleshooting Guide

## "Access to localhost denied" Error

### Possible Causes and Solutions

#### 1. Port Already in Use (AirPlay Receiver on macOS)
**Symptom**: Error message mentions "Address already in use" or port 5000 is blocked.

**Solution**:
- Run the startup script which will automatically handle this
- Or manually disable AirPlay Receiver:
  - System Settings > General > AirDrop & Handoff > AirPlay Receiver (Off)
- Or use a different port (the script will automatically switch to 5001)

#### 2. CORS Issues
**Symptom**: Browser console shows CORS errors or "Access denied" when making API calls.

**Solution**:
- The backend is configured to allow all origins (`origins: "*"`)
- Make sure Flask-CORS is installed: `pip install Flask-CORS`
- Check that the backend is running and accessible

#### 3. Firewall Blocking Localhost
**Symptom**: Cannot connect to localhost from browser or curl.

**Solution**:
- Check if your firewall is blocking localhost connections
- On macOS: System Settings > Network > Firewall (make sure it allows localhost)
- On Linux: Check `iptables` or `ufw` settings
- On Windows: Check Windows Firewall settings

#### 4. Flask Server Not Running
**Symptom**: Connection refused or connection timeout.

**Solution**:
- Make sure the Flask server is running
- Check the port in `.env` file (should be 5000 or 5001)
- Verify by visiting: `http://localhost:5000/api/docs/` (Swagger UI)

#### 5. Using Wrong Port
**Symptom**: Getting 403 from AirPlay instead of Flask responses.

**Solution**:
- Check what's actually running on port 5000:
  ```bash
  lsof -i :5000  # macOS/Linux
  netstat -ano | findstr :5000  # Windows
  ```
- If AirPlay is using it, the startup script should auto-switch to 5001
- Make sure your frontend is pointing to the correct port

### Testing the Backend

1. **Check if server is running**:
   ```bash
   curl http://localhost:5000/api/v1/products
   ```

2. **Check Swagger UI**:
   Open browser: `http://localhost:5000/api/docs/`

3. **Check what's on the port**:
   ```bash
   # macOS/Linux
   lsof -i :5000
   
   # Windows
   netstat -ano | findstr :5000
   ```

### Common Commands

```bash
# Stop any process on port 5000
# macOS/Linux
lsof -ti:5000 | xargs kill -9

# Windows
for /f "tokens=5" %a in ('netstat -ano ^| findstr ":5000" ^| findstr "LISTENING"') do taskkill /F /PID %a

# Restart backend
cd backend
source venv/bin/activate
python run.py
```

