# Run from the package folder: Rscript data-raw/build.R
read <- function(f) read.csv(file.path("data-raw", f), stringsAsFactors = FALSE)
cgpa_rules <- read("cgpa_rules.csv")
early_decision <- read("early_decision.csv")[
  c("unitid", "college", "cds_edition", "ed_applicants", "ed_admitted",
    "all_applicants", "all_admitted", "source_url")]
us <- c("A+" = 4, A = 4, "A-" = 3.7, "B+" = 3.3, B = 3, "B-" = 2.7, "C+" = 2.3,
        C = 2, "C-" = 1.7, "D+" = 1.3, D = 1, "D-" = 0.7, F = 0,
        P = NA, W = NA, IP = NA)
ten <- c(O = 10, "A+" = 9, A = 8, "B+" = 7, B = 6, C = 5, P = 4, F = 0, Ab = 0,
         W = NA)
grade_scales <- data.frame(
  scale = rep(c("us", "ten_point"), c(length(us), length(ten))),
  grade = c(names(us), names(ten)), points = unname(c(us, ten)),
  stringsAsFactors = FALSE)
dir.create("data", showWarnings = FALSE)
for (d in c("cgpa_rules", "early_decision", "grade_scales"))
  save(list = d, file = file.path("data", paste0(d, ".rda")), version = 2,
       compress = "xz")
