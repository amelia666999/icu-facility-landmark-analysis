# Local SQL input policy

The repository does not include database-specific SQL or any restricted data. To run `00_extract_local.R`, create a local SQL file from the approved study extraction specification and execute it only against an authorized local MIMIC-IV/eICU-CRD installation. The SQL file and output must remain outside the public repository.

Set credentials only as process-level environment variables. Never place these values in the repository, command history, issue tracker, logs, or manuscript supplements.

