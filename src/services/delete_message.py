from bson import ObjectId
# from bson.errors import InvalidId
from utils.db import get_database


def delete_message(message_id: str) -> dict:
    """Delete a contact message by its MongoDB ObjectId.

    Returns a result dict with `deleted` (bool) and `error` (str | None).
    """
    if not message_id or not ObjectId.is_valid(message_id):
        return {"deleted": False, "error": "invalid_id"}

    db = get_database()
    collection = db["contactmessages"]
    result = collection.delete_one({"_id": ObjectId(message_id)})

    if result.deleted_count == 1:
        return {"deleted": True, "error": None}

    return {"deleted": False, "error": "not_found"}