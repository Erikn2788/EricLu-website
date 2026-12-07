
library(readxl)

# Check that RStudio is in the website project
stopifnot(file.exists("_quarto.yml"))

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

url <- "https://archive.ics.uci.edu/static/public/350/default%2Bof%2Bcredit%2Bcard%2Bclients.zip"

zip_file <- "data/raw/blog10_original.zip"

download.file(url, zip_file, mode = "wb")

# Extract the original Excel file
extract_dir <- file.path(tempdir(), "blog10_data")
dir.create(extract_dir, showWarnings = FALSE)

unzip(zip_file, exdir = extract_dir)

xls_file <- list.files(
  extract_dir,
  pattern = "\\.xls$",
  recursive = TRUE,
  full.names = TRUE
)[1]

# The actual variable names are in the second row
data <- read_excel(xls_file, skip = 1)

names(data) <- make.names(names(data))
names(data)[ncol(data)] <- "default_next_month"

# Remove customer ID
data$ID <- NULL
data$default_next_month <- as.integer(data$default_next_month)

# Save as CSV
output_file <- "data/raw/blog10_credit_default.csv"
write.csv(data, output_file, row.names = FALSE)

cat("Rows:", nrow(data), "\n")
cat("Predictors:", ncol(data) - 1, "\n")
cat("Missing values:", sum(is.na(data)), "\n")

cat("\nDefault rate:\n")
print(prop.table(table(data$default_next_month)))

cat("\nSaved to:\n")
print(normalizePath(output_file))
