# Credential-free database connector. Set DB_* environment variables locally.
# Never commit a .env file, passwords, or database configuration.

connect_from_env <- function(database_key) {
  stopifnot(database_key %in% c("MIMIC", "EICU"))
  prefix <- toupper(database_key)
  required <- paste0(prefix, c("_DB", "_HOST", "_PORT", "_USER", "_PASSWORD"))
  missing <- required[!nzchar(Sys.getenv(required))]
  if (length(missing)) stop("Missing environment variables: ", paste(missing, collapse = ", "))
  DBI::dbConnect(
    RPostgres::Postgres(),
    dbname = Sys.getenv(paste0(prefix, "_DB")),
    host = Sys.getenv(paste0(prefix, "_HOST")),
    port = as.integer(Sys.getenv(paste0(prefix, "_PORT"))),
    user = Sys.getenv(paste0(prefix, "_USER")),
    password = Sys.getenv(paste0(prefix, "_PASSWORD"))
  )
}

