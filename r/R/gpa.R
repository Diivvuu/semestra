scale_points <- function(scale) {
  if (is.character(scale)) {
    known <- unique(semestra::grade_scales$scale)
    if (length(scale) != 1L || !scale %in% known) {
      stop("`scale` must be one of ", paste0('"', known, '"', collapse = ", "),
           ", or a named numeric vector of points", call. = FALSE)
    }
    rows <- semestra::grade_scales[semestra::grade_scales$scale == scale, ]
    return(stats::setNames(rows$points, rows$grade))
  }
  labels <- names(scale)
  if (!is.numeric(scale) || is.null(labels) || anyNA(labels) ||
      any(labels == "") || anyDuplicated(labels)) {
    stop("a custom `scale` must be a numeric vector with one unique name ",
         "for each grade", call. = FALSE)
  }
  scale
}

check_credits <- function(credits, n) {
  if (!is.numeric(credits) || !length(credits) %in% c(1L, n)) {
    stop("`credits` must be numeric, with one value or one for each grade",
         call. = FALSE)
  }
  if (any(!is.finite(credits)) || any(credits < 0)) {
    stop("`credits` must not be missing or negative", call. = FALSE)
  }
  rep_len(credits, n)
}

grade_points <- function(grades, scale = "us") {
  points <- scale_points(scale)
  grades <- trimws(as.character(grades))
  grades[!is.na(grades) & grades == ""] <- NA
  unknown <- setdiff(grades[!is.na(grades)], names(points))
  if (length(unknown)) {
    stop("grades not in the scale: ", paste(unknown, collapse = ", "),
         call. = FALSE)
  }
  unname(points[match(grades, names(points))])
}

gpa <- function(grades, credits = 1, scale = "us") {
  points <- grade_points(grades, scale)
  credits <- check_credits(credits, length(points))
  counted <- !is.na(points) & credits > 0
  if (!any(counted)) return(NA_real_)
  sum(points[counted] * credits[counted]) / sum(credits[counted])
}

gpa_by_term <- function(term, grades, credits = 1, scale = "us") {
  points <- grade_points(grades, scale)
  n <- length(points)
  if (length(term) != n || anyNA(term)) {
    stop("`term` must have one value for each grade, none of them missing",
         call. = FALSE)
  }
  credits <- check_credits(credits, n)
  term <- as.character(term)
  terms <- unique(term)
  counted <- ifelse(is.na(points), 0, credits)
  product <- ifelse(is.na(points), 0, points * credits)
  total <- function(x) {
    as.vector(vapply(terms, function(t) sum(x[term == t]), numeric(1)))
  }
  counted <- total(counted)
  product <- total(product)
  ratio <- function(a, b) ifelse(b > 0, a / b, NA_real_)
  data.frame(term = terms, credits = total(credits), gpa_credits = counted,
             gpa = ratio(product, counted),
             cgpa = ratio(cumsum(product), cumsum(counted)),
             stringsAsFactors = FALSE)
}

gpa_needed <- function(current, credits, target, remaining, max = 4) {
  values <- list(current, credits, target, remaining, max)
  if (!all(vapply(values, is.numeric, logical(1)))) {
    stop("all arguments must be numeric", call. = FALSE)
  }
  if (any(credits < 0, na.rm = TRUE) || any(remaining <= 0, na.rm = TRUE)) {
    stop("`credits` must not be negative and `remaining` must be above zero",
         call. = FALSE)
  }
  needed <- (target * (credits + remaining) - current * credits) / remaining
  data.frame(needed = needed, reachable = needed <= max + 1e-9)
}
