
import boto3
import tarfile
from datetime import datetime, timezone
from pathlib import Path
from dotenv import load_dotenv
import os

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

    # Upload progress tracking
    total = archive.stat().st_size
    uploaded = 0

    def progress(bytes_transferred):
        global uploaded
        uploaded += bytes_transferred

        percentage = uploaded / total * 100
        bar_length = 30
        filled = int(bar_length * uploaded / total)
        bar = "#" * filled + "-" * (bar_length - filled)

        print(
            f"\rUploading: [{bar}] {percentage:.2f}% "
            f"({uploaded / 1024 / 1024:.2f} / {total / 1024 / 1024:.2f} MB)",
            end="",
            flush=True
        )

    # Upload to S3
    s3.upload_file(
        str(archive),
        "minecraft-worlds",
        f"backups/{filename}",
        Callback=progress
    )

    print("\nUpload complete!")

    # Delete local archive after successful upload
    archive.unlink()

    print(f"Backup successful: {filename}")

except Exception as e:
    print(f"\nBackup failed: {e}")
