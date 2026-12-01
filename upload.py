import boto3
import tarfile
from datetime import datetime, timezone
from pathlib import Path
from dotenv import load_dotenv

load_dotenv()

s3 = boto3.client("s3")

archive = Path("world.tar.gz")

try:
    # Create archive
    with tarfile.open(archive, "w:gz") as tar:
        tar.add("world", arcname="world")

    # Generate timestamp
    timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%d_%H-%M-%S")
    filename = f"world_{timestamp}.tar.gz"

    # Upload to S3
    s3.upload_file(
        str(archive),
        "minecraft-worlds",
        f"backups/{filename}"
    )

    # Delete local archive after successful upload
    archive.unlink()

    print(f"Backup successful: {filename}")

except Exception as e:
    print(f"Backup failed: {e}")