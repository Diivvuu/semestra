admission_rates <- function(ed_applicants, ed_admitted, all_applicants,
                            all_admitted) {
  counts <- list(ed_applicants, ed_admitted, all_applicants, all_admitted)
  sizes <- lengths(counts)
  if (!all(vapply(counts, is.numeric, logical(1))) ||
      !all(sizes %in% c(1L, max(sizes)))) {
    stop("all counts must be numeric and of the same length", call. = FALSE)
  }
  other_applicants <- all_applicants - ed_applicants
  other_admitted <- all_admitted - ed_admitted
  bad <- unlist(counts) < 0
  if (any(bad, na.rm = TRUE) ||
      any(ed_admitted > ed_applicants, na.rm = TRUE) ||
      any(other_admitted < 0 | other_applicants < other_admitted,
          na.rm = TRUE)) {
    stop("counts do not fit together: admitted students cannot exceed ",
         "applicants in either group", call. = FALSE)
  }
  rate <- function(a, b) ifelse(b > 0, a / b, NA_real_)
  data.frame(ed_rate = rate(ed_admitted, ed_applicants),
             other_rate = rate(other_admitted, other_applicants),
             overall_rate = rate(all_admitted, all_applicants),
             ed_share = rate(ed_admitted, all_admitted))
}
