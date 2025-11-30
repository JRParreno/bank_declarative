from flask import Blueprint, jsonify, request
from flask_cors import cross_origin
from flask_restx import Namespace, Resource, fields
from app.api.v1.applications_service import ApplicationsService

applications_bp = Blueprint('applications', __name__)
applications_ns = Namespace('applications', description='Application operations')
applications_service = ApplicationsService()

# Swagger models
application_submit_request_model = applications_ns.model('ApplicationSubmitRequest', {
    'step_data': fields.Raw(required=True, description='Step data dictionary'),
    'application_source': fields.String(required=True, description='Application source'),
    'source_metadata': fields.Raw(description='Source metadata'),
})

application_response_model = applications_ns.model('ApplicationResponse', {
    'success': fields.Boolean(required=True),
    'application_id': fields.String(required=True),
    'status': fields.String(required=True),
    'next_actions': fields.List(fields.String()),
})


# Swagger/RESTX endpoints
@applications_ns.route('/products/<product_id>/applications')
class ApplicationSubmit(Resource):
    @applications_ns.doc('submit_application')
    @applications_ns.expect(application_submit_request_model)
    @applications_ns.marshal_with(application_response_model)
    def post(self, product_id):
        """Submit application for a product"""
        try:
            data = request.json
            step_data = data.get('step_data', {})
            application_source = data.get('application_source', 'DIGITAL')
            source_metadata = data.get('source_metadata', {})

            result = applications_service.submit_application(
                product_id=product_id,
                step_data=step_data,
                application_source=application_source,
                source_metadata=source_metadata,
            )

            if result:
                return {
                    'success': True,
                    'application_id': result['application_id'],
                    'status': result['status'],
                    'next_actions': result.get('next_actions', []),
                }, 200
            else:
                applications_ns.abort(400, 'Failed to submit application')
        except Exception as e:
            applications_ns.abort(500, str(e))


# Legacy blueprint endpoints
@applications_bp.route('/products/<product_id>/applications', methods=['POST', 'OPTIONS'])
@cross_origin()
def submit_application(product_id):
    """Submit application for a product"""
    if request.method == 'OPTIONS':
        return jsonify({}), 200

    try:
        data = request.json
        step_data = data.get('step_data', {})
        application_source = data.get('application_source', 'DIGITAL')
        source_metadata = data.get('source_metadata', {})

        result = applications_service.submit_application(
            product_id=product_id,
            step_data=step_data,
            application_source=application_source,
            source_metadata=source_metadata,
        )

        if result:
            return jsonify({
                'success': True,
                'application_id': result['application_id'],
                'status': result['status'],
                'next_actions': result.get('next_actions', []),
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': 'Failed to submit application'
            }), 400
    except Exception as e:
        return jsonify({
            'success': False,
            'message': str(e)
        }), 500

