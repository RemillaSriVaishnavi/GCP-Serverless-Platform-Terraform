import json
from google.cloud import storage
from flask import Request

def upload_file(request: Request):
    if 'file' not in request.files:
        return ('No file provided', 400)

    file = request.files['file']

    client = storage.Client()
    bucket_name = "serverless-platform-project-upload-bucket"
    bucket = client.bucket(bucket_name)

    blob = bucket.blob(file.filename)
    blob.upload_from_file(file)

    log = {
        "severity": "INFO",
        "message": f"Uploaded {file.filename}",
        "service_context": {"service": "upload-function"}
    }

    print(json.dumps(log))

    return json.dumps({
        "filename": file.filename,
        "bucket": bucket_name
    }), 201