"""Acquire and verify the original CGMacros research archive."""

import hashlib
import os
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

ARCHIVE = ROOT / "data/raw/cgmacros(1).zip"

URL = (
    "https://drive.google.com/file/d/"
    "1NlBCxULJwwOeYYUlS4Rfc-8DehlLkoCM"
    "/view?usp=sharing"
)

EXPECTED_SHA256 = (
    "9279358e4084a56a27ccb2ab75e9dc3e"
    "46033ca381300fc51d2c9f0db3d2a30a"
)

EXPECTED_SIZE = 47_966_662


def sha256(path):
    digest = hashlib.sha256()

    with path.open("rb") as stream:
        for chunk in iter(
            lambda: stream.read(1024 * 1024), b""
        ):
            digest.update(chunk)

    return digest.hexdigest()


def verify(path):
    if path.stat().st_size != EXPECTED_SIZE:
        raise RuntimeError(
            f"Unexpected archive size: {path.stat().st_size}"
        )

    actual = sha256(path)

    if actual != EXPECTED_SHA256:
        raise RuntimeError(
            f"SHA-256 mismatch:\n"
            f"Expected: {EXPECTED_SHA256}\n"
            f"Actual:   {actual}"
        )

    print(f"Verified SHA-256: {actual}")


def main():
    ARCHIVE.parent.mkdir(parents=True, exist_ok=True)

    if ARCHIVE.exists():
        print("Existing CGMacros archive found.")
        verify(ARCHIVE)
        print("Data acquisition complete. Download skipped.")
        return

    import gdown

    print("Downloading original CGMacros archive...")

    with tempfile.TemporaryDirectory(
        prefix=".cgm-download-",
        dir=ARCHIVE.parent,
    ) as temporary:

        candidate = Path(temporary) / "cgmacros.zip"

        result = gdown.download(
            url=os.environ.get("CGM_ARCHIVE_URL", URL),
            output=str(candidate),
            quiet=False,
            fuzzy=True,
        )

        if result is None or not candidate.is_file():
            raise RuntimeError("CGMacros download failed.")

        verify(candidate)

        os.replace(candidate, ARCHIVE)

    print(f"Verified archive saved to: {ARCHIVE}")
    print("Data acquisition complete.")


if __name__ == "__main__":
    main()
