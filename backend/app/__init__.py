from flask import Flask
from flask_cors import CORS
from flask_restx import Api
from app.config.settings import Config


def create_app(config_class=Config):
    app = Flask(__name__)
    app.config.from_object(config_class)
    
    # Enable CORS for frontend - allow all origins and methods
    # Explicitly allow localhost and all origins for development
    CORS(app, 
         resources={
             r"/api/*": {
                 "origins": ["*", "http://localhost:*", "http://127.0.0.1:*"],
                 "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS", "PATCH"],
                 "allow_headers": ["Content-Type", "Authorization", "X-Requested-With"],
                 "expose_headers": ["Content-Type"],
                 "supports_credentials": True,
                 "max_age": 3600
             }
         },
         supports_credentials=True,
         allow_headers=["Content-Type", "Authorization", "X-Requested-With"],
         expose_headers=["Content-Type"])
    
    # Initialize Swagger/OpenAPI documentation
    api = Api(
        app,
        version='1.0',
        title='Declarative Bank Application API',
        description='REST API for declarative bank application system',
        doc='/api/docs/',  # Swagger UI will be available at /api/docs/
        prefix='/api/v1'
    )
    
    # Register namespaces
    from app.api.v1 import products_ns, qr_codes_ns, lov_ns, forms_ns, applications_ns
    api.add_namespace(products_ns)
    api.add_namespace(qr_codes_ns)
    api.add_namespace(lov_ns)
    api.add_namespace(forms_ns)
    api.add_namespace(applications_ns)
    
    # Also register the old blueprints for compatibility
    from app.api.v1 import api_bp, forms_bp
    app.register_blueprint(api_bp, url_prefix='/api/v1')
    app.register_blueprint(forms_bp, url_prefix='/api/v1/forms')
    
    return app

