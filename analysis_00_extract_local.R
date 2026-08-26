# Run only on an authorized local database copy.
# Usage: Rscript analysis/00_extract_local.R MIMIC path/to/query.sql output.csv

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3L) stop("Usage: Rscript analysis/00_extract_local.R MIMIC|EICU query.sql output.csv")
config_script <- if (file.exists("R/db_config.R")) "R/db_config.R" else "db_config.R"
source(config_script)
database_key <- toupper(args[[1L]])
query_path <- normalizePath(args[[2L]], mustWork = TRUE)
output_path <- args[[3L]]
sql <- paste(readLines(query_path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
con <- connect_from_env(database_key)
on.exit(DBI::dbDisconnect(con), add = TRUE)
dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
result <- DBI::dbGetQuery(con, sql)
readr::write_csv(result, output_path)
cat("Extracted", nrow(result), "rows to", output_path, "\n")
