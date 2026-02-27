import json
from google.cloud import monitoring_v3

def process_file(event, context):

    file_name = event['name']
    size = event['size']

    client = monitoring_v3.MetricServiceClient()
    project_name = f"projects/serverless-platform-project"

    series = monitoring_v3.TimeSeries()
    series.metric.type = "custom.googleapis.com/files_processed_count"
    series.resource.type = "global"

    point = series.points.add()
    point.value.int64_value = 1

    client.create_time_series(name=project_name, time_series=[series])

    log = {
        "severity": "INFO",
        "message": f"Processed {file_name} of size {size}",
        "service_context": {"service": "process-function"}
    }

    print(json.dumps(log))