rule_bands <- function(rule) {
  known <- unique(semestra::cgpa_rules$rule)
  if (!is.character(rule) || length(rule) != 1L || !rule %in% known) {
    stop("unknown `rule`. See `cgpa_rules$rule` for the rules available",
         call. = FALSE)
  }
  bands <- semestra::cgpa_rules[semestra::cgpa_rules$rule == rule, ]
  bands[order(bands$cgpa_from), ]
}

cgpa_to_percentage <- function(cgpa, rule) {
  bands <- rule_bands(rule)
  if (!is.numeric(cgpa)) stop("`cgpa` must be numeric", call. = FALSE)
  if (any(cgpa < 0 | cgpa > 10, na.rm = TRUE)) {
    stop("`cgpa` must be between 0 and 10", call. = FALSE)
  }
  band <- findInterval(cgpa, bands$cgpa_from)
  result <- bands$multiplier[band] * cgpa + bands$offset[band]
  # The small allowance keeps exact whole numbers from moving up.
  if (bands$rounding[1] == "up") result <- ceiling(result - 1e-9)
  pmax(result, 0)
}

percentage_to_cgpa <- function(percentage, rule, digits = 2) {
  rule_bands(rule)
  if (!is.numeric(percentage)) {
    stop("`percentage` must be numeric", call. = FALSE)
  }
  if (length(digits) != 1L || !digits %in% 0:4) {
    stop("`digits` must be a whole number from 0 to 4", call. = FALSE)
  }
  steps <- seq(0, 10^(digits + 1)) / 10^digits
  reached <- cgpa_to_percentage(steps, rule)
  vapply(percentage, function(p) {
    if (is.na(p)) return(NA_real_)
    enough <- which(reached >= p - 1e-9)
    if (length(enough)) steps[enough[1]] else NA_real_
  }, numeric(1))
}
