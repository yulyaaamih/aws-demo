import boto3

s3 = boto3.client(
    "s3",
    endpoint_url="http://localhost:4566",
    aws_access_key_id="demo",
    aws_secret_access_key="demo",
    region_name="us-east-1",
)
print(s3.list_buckets())

if __name__ == "__main__":
    pass
