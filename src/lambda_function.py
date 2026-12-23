import json
import os

from services.delete_message import delete_message

def _response(status_code: int, body: dict) -> dict:
    return {
        "statusCode": status_code,
        "body": json.dumps(body),
    }

def lambda_handler(event, context):
    # http_method = event.get("requestContext", {}).get("http", {}).get("method")
    # path = event.get("rawPath", "")
    # message_id = path.rsplit("/", 1)[-1]
    
    action = event.get("action")
    message_id = event.get("messageId")

    # Get health
    # if http_method == "GET" and path == "/health":
    if action == "health":
        return _response(200, {
            "success": True,
            "message": "Lambda API is running",
        })
        
    # DELETE /messages/{id}
    # if http_method == "DELETE" and path.startswith("/messages/"):
    if action == "delete_message":
        result = delete_message(message_id)

        if result["deleted"]:
            return _response(200, {
                "success": True,
                "message": "Message deleted successfully",
            })

        if result["error"] == "invalid_id":
            return _response(400, {
                "success": False,
                "message": "Invalid message id",
            })

    return _response(404, {
        "success": False,
        "message": "Route not found",
    })