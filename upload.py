
import boto3
import tarfile
from datetime import datetime, timezone
from pathlib import Path
from dotenv import load_dotenv

load_dotenv()

# Configuration
BUCKET = "minecraft-worlds"
PREFIX = "backups/"
MAX_BACKUPS = 5

s3 = boto3.client("s3")

archive = Path("world.tar.gz")

try:
    # Create archive
    print("Creating backup archive...")

    with tarfile.open(archive, "w:gz") as tar:
        tar.add("world", arcname="world")

    # Generate timestamp
    timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%d_%H-%M-%S")
    filename = f"world_{timestamp}.tar.gz"
    object_key = f"{PREFIX}{filename}"

    # Upload progress tracking
    total = archive.stat().st_size
    uploaded = 0

    def progress(bytes_transferred):
        global uploaded
        uploaded += bytes_transferred

        percentage = uploaded / total * 100
        bar_length = 30
        filled = int(bar_length * percentage / 100)
        bar = "#" * filled + "-" * (bar_length - filled)

        print(
            f"\rUploading: [{bar}] {percentage:.2f}% "
            f"({uploaded / 1024 / 1024:.2f} / "
            f"{total / 1024 / 1024:.2f} MB)",
            end="",
            flush=True
        )

    # Upload to S3
    print("Uploading backup...")

    s3.upload_file(
        str(archive),
        BUCKET,
        object_key,
        Callback=progress
    )

    print("\nUpload complete!")

    # Delete local archive after successful upload
    archive.unlink()

    print(f"Backup successful: {filename}")

    # List existing backups
    print("\nChecking backup retention...")

    response = s3.list_objects_v2(
        Bucket=BUCKET,
        Prefix=PREFIX
    )

    backups = response.get("Contents", [])

    # Handle pagination
    while response.get("IsTruncated"):
        response = s3.list_objects_v2(
            Bucket=BUCKET,
            Prefix=PREFIX,
            ContinuationToken=response["NextContinuationToken"]
        )
        backups.extend(response.get("Contents", []))

    # Sort backups by creation/modification time
    backups.sort(key=lambda obj: obj["LastModified"])

    # Delete oldest backups if limit exceeded
    excess = len(backups) - MAX_BACKUPS

    if excess > 0:
        print(f"Removing {excess} oldest backup(s)...")

        for backup in backups[:excess]:
            s3.delete_object(
                Bucket=BUCKET,
                Key=backup["Key"]
            )

            print(f"Deleted: {backup['Key']}")

    else:
        print(f"Backup count: {len(backups)}/{MAX_BACKUPS}")

    print("\nBackup retention completed!")

except Exception as e:
    print(f"\nBackup failed: {e}")
