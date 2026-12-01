import boto3
import tarfile
from pathlib import Path
from dotenv import load_dotenv

load_dotenv()

s3 = boto3.client("s3")

BUCKET = "minecraft-worlds"
BACKUP_DIR = "backups/"
ARCHIVE = Path("latest_backup.tar.gz")
WORLD_DIR = Path(".")

# Find latest backup
response = s3.list_objects_v2(
    Bucket=BUCKET,
    Prefix=BACKUP_DIR
)

files = response.get("Contents", [])

if not files:
    raise Exception("No backups found!")

latest = max(files, key=lambda x: x["LastModified"])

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