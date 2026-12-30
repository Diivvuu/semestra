library(semestra)
near <- function(a, b, tol = 1e-9) isTRUE(all.equal(a, b, tolerance = tol))
fails <- function(expr, text) {
  m <- tryCatch({ expr; "" }, error = conditionMessage)
  grepl(text, m, fixed = TRUE)
}

# Averages, checked by hand
stopifnot(
  near(gpa(c("A-", "B+", "A", "P"), c(4, 4, 3, 1)), 40 / 11),
  near(gpa(c("A", "B")), 3.5),
  near(gpa(c("O", "B"), c(3, 1), "ten_point"), 9),
  near(gpa(c("HD", "Pass"), scale = c(HD = 7, Pass = NA)), 7),
  near(gpa(factor(c("A", "C"))), 3),
  near(gpa(c("A", "", NA), 3), 4),
  is.na(gpa(c("P", "W"), 3)),
  is.na(gpa(character(0))),
  identical(grade_points(c("A", " B ", NA)), c(4, 3, NA)),
  fails(gpa(c("A", "Z")), "not in the scale: Z"),
  fails(gpa("A", scale = "uk"), "`scale` must be one of"),
  fails(gpa("A", scale = c(4, 3)), "custom `scale`"),
  fails(gpa(c("A", "B", "C"), c(1, 2)), "`credits` must be numeric"),
  fails(gpa("A", -1), "missing or negative"),
  fails(gpa("A", NA_real_), "missing or negative")
)

# Terms: the cumulative average is weighted by credits
t <- gpa_by_term(c("S1", "S1", "S0", "S0", "S2"), c("A-", "B+", "B", "P", "W"),
                 c(4, 4, 2, 1, 3))
stopifnot(
  identical(t$term, c("S1", "S0", "S2")),
  near(t$credits, c(8, 3, 3)), near(t$gpa_credits, c(8, 2, 0)),
  near(t$gpa[1:2], c(3.5, 3)), is.na(t$gpa[3]),
  near(t$cgpa, c(3.5, 3.4, 3.4)),
  fails(gpa_by_term("a", c("A", "B")), "`term` must have")
)

n <- gpa_needed(2.8, 60, c(3, 3.2), 15)
stopifnot(near(n$needed, c(3.8, 4.8)), identical(n$reachable, c(TRUE, FALSE)),
          gpa_needed(3, 30, 3.5, 30)$reachable,
          fails(gpa_needed(3, 30, 3.5, 0), "above zero"))

# Figures printed in the source documents
stopifnot(
  near(cgpa_to_percentage(8.2, "vtu_2022"), 82),
  near(cgpa_to_percentage(8.2, "vtu_2021"), 74.5),
  near(cgpa_to_percentage(c(6.25, 6.75, 7.25, 7.75, 8.25), "makaut"),
       c(55, 60, 65, 70, 75)),
  near(cgpa_to_percentage(8, "jntuh"), 75),
  near(cgpa_to_percentage(7.4, "aktu"), 74),
  near(cgpa_to_percentage(7.4, "aktu_2018"), 66.5),
  near(cgpa_to_percentage(7.5, "bhu"), 70.5),
  identical(cgpa_to_percentage(c(6.99, 7, 7.5, 8, 9, 10), "mumbai"),
            c(62, 64, 68, 72, 79, 86)),
  identical(cgpa_to_percentage(c(0, NA), "makaut"), c(0, NA)),
  fails(cgpa_to_percentage(8, "nowhere"), "unknown `rule`"),
  fails(cgpa_to_percentage(11, "vit"), "between 0 and 10"),
  length(cgpa_to_percentage(numeric(0), "vit")) == 0
)

# Every rule: rises with CGPA, and the way back is the lowest CGPA that is enough
x <- seq(0, 10, 0.01)
for (r in unique(cgpa_rules$rule)) {
  p <- cgpa_to_percentage(x, r)
  stopifnot(!is.unsorted(p), p >= 0, p <= 100)
  for (goal in c(50, 60, 63, 75)) {
    back <- percentage_to_cgpa(goal, r)
    stopifnot(cgpa_to_percentage(back, r) >= goal - 1e-9,
              cgpa_to_percentage(back - 0.01, r) < goal)
  }
}
stopifnot(near(percentage_to_cgpa(60, "makaut"), 6.75),
          near(percentage_to_cgpa(60, "vit", 0), 6),
          is.na(percentage_to_cgpa(99, "makaut")),
          identical(percentage_to_cgpa(c(NA, 80), "vit"), c(NA, 8)))

# Data
stopifnot(
  !anyNA(cgpa_rules), nzchar(cgpa_rules$quote), nzchar(cgpa_rules$source_url),
  cgpa_rules$rounding %in% c("none", "up"),
  cgpa_rules$status %in% c("current", "superseded"),
  nrow(early_decision) == 54, !anyNA(early_decision),
  !anyDuplicated(early_decision$unitid)
)

e <- early_decision
a <- admission_rates(e$ed_applicants, e$ed_admitted, e$all_applicants,
                     e$all_admitted)
brown <- which(e$college == "Brown University")
stopifnot(
  near(round(100 * unlist(a[brown, ], use.names = FALSE), 1),
       c(17.9, 4.8, 6.3, 33.5)),
  fails(admission_rates(10, 11, 100, 50), "do not fit together"),
  fails(admission_rates(10, 5, 100, 4), "do not fit together")
)
