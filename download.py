
import boto3
import tarfile
import re
from datetime import datetime
from pathlib import Path
from dotenv import load_dotenv

load_dotenv()

s3 = boto3.client("s3")

BUCKET = "minecraft-worlds"
BACKUP_DIR = "backups/"
ARCHIVE = Path("latest_backup.tar.gz")
WORLD_DIR = Path(".")

# Extract timestamp from filename
def extract_timestamp(obj):
    filename = obj["Key"].split("/")[-1]

    match = re.search(
        r"world_(\d{4}-\d{2}-\d{2}_\d{2}-\d{2}-\d{2})\.tar\.gz$",
        filename
    )

    if not match:
        return None

    return datetime.strptime(
        match.group(1),
        "%Y-%m-%d_%H-%M-%S"
    )


# List all backups with pagination
response = s3.list_objects_v2(
    Bucket=BUCKET,
    Prefix=BACKUP_DIR
)

files = response.get("Contents", [])

while response.get("IsTruncated"):
    response = s3.list_objects_v2(
        Bucket=BUCKET,
        Prefix=BACKUP_DIR,
        ContinuationToken=response["NextContinuationToken"]
    )
    files.extend(response.get("Contents", []))


# Keep only valid backup files
valid_files = [
    file for file in files
    if extract_timestamp(file) is not None
]

if not valid_files:
    raise Exception("No valid backups found!")

# Find latest backup using filename timestamp
latest = max(valid_files, key=extract_timestamp)

print(f"Latest backup: {latest['Key']}")

try:
    # Download
    s3.download_file(BUCKET, latest["Key"], str(ARCHIVE))

    # Extract
    with tarfile.open(ARCHIVE, "r:gz") as tar:
        tar.extractall(path=WORLD_DIR, filter="data")

    print("World restored successfully!")

finally:
    # Delete downloaded archive
    if ARCHIVE.exists():
        ARCHIVE.unlink()
