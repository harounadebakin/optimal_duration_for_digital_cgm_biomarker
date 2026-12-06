"""Verify the exact supplied archive without extracting or altering it."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import zipfile


def verify(path, expected):
    path = Path(path)
    with path.open("rb") as handle:
        actual = hashlib.file_digest(handle, "sha256").hexdigest()
    if actual != expected:
        raise ValueError("SHA-256 mismatch; refusing to proceed")
    with zipfile.ZipFile(path) as archive:
        entries = archive.infolist()
        bad = archive.testzip()
        if bad is not None:
            raise ValueError(f"ZIP CRC failure: {bad}")
        unsafe = [e.filename for e in entries if e.filename != "/" and
                  (PurePosixPath(e.filename).is_absolute() or
                   ".." in PurePosixPath(e.filename).parts or "\\" in e.filename)]
        if unsafe:
            raise ValueError(f"Unsafe archive paths: {unsafe}")
        return {"sha256": actual, "bytes": path.stat().st_size,
                "entries": len(entries), "crc_passed": True,
                "root_marker_present": any(e.filename == "/" for e in entries),
                "extracted": False}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive")
    parser.add_argument("sha256")
    parser.add_argument("output")
    args = parser.parse_args()
    result = verify(args.archive, args.sha256)
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    temporary = output.with_suffix(".tmp")
    temporary.write_text(json.dumps(result, indent=2) + "\n")
    temporary.replace(output)
    print("Archive integrity verified")
