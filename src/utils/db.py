import os
from pymongo import MongoClient

_client: MongoClient | None = None

def get_database():
    """Return the contact_messages collection using a cached client.

    The client is created lazily and reused across Lambda invocations
    (warm starts) to avoid re-establishing the connection every time.
    """
    global _client
    uri = os.environ.get("MONGODB_URI")
    db_name = os.environ.get("MONGODB_DB", "myservices")
    
    if not uri:
        raise ValueError("MONGODB_URI environment variable is not set")
    
    if _client is None:
        _client = MongoClient(uri, serverSelectionTimeoutMS=5000)

    return _client[db_name]