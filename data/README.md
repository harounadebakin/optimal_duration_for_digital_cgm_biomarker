# Data policy
The original CGMacros research archive is automatically
acquired and verified when running:

```bash
pixi run --locked reproduce
```

Data acquisition alone can be executed using:

```bash
pixi run --locked acquire-data
```

Source:
https://drive.google.com/file/d/1NlBCxULJwwOeYYUlS4Rfc-8DehlLkoCM/view?usp=sharing

Expected location: `raw/cgmacros(1).zip`.

Expected size: 47,966,662 bytes.

The downloadable archive has been verified to match the
original research archive byte-for-byte. Existing valid
archives are reused. Invalid archives are rejected.

Access and redistribution remain subject to applicable
dataset licensing and data-use terms.
Expected SHA-256: `9279358e4084a56a27ccb2ab75e9dc3e46033ca381300fc51d2c9f0db3d2a30a`.
Do not commit or redistribute raw or participant-level derived data. Dataset licensing must be checked in Phase 1. The archive contains a root directory marker `/`; do not use blind extraction. Phase 1 must safely ignore that marker and validate all extraction paths.
