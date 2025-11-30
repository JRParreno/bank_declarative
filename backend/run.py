from app import create_app
from app.config.settings import Config

app = create_app(Config)

if __name__ == '__main__':
    # Allow access from localhost and all network interfaces
    # Use 0.0.0.0 to allow connections from localhost, 127.0.0.1, and other devices on network
    app.run(
        host=Config.HOST,  # '0.0.0.0' allows access from localhost and network
        port=Config.PORT,
        debug=Config.DEBUG,
        threaded=True  # Enable threading for better handling of concurrent requests
    )

