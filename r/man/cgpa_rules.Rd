\name{cgpa_rules}
\alias{cgpa_rules}
\docType{data}
\title{CGPA to Percentage Rules of Indian Universities}
\description{
Published rules that turn a cumulative grade point average (CGPA) into a
percentage, each with the clause it comes from.
}
\usage{cgpa_rules}
\format{
A data frame with one row for each rule, or for each part of a rule that changes
at some CGPA.
\describe{
  \item{\code{rule}}{Name used by \code{\link{cgpa_to_percentage}}.}
  \item{\code{university}, \code{state}}{The university and its state.}
  \item{\code{applies_to}}{Programmes, schemes or years the document covers.}
  \item{\code{status}}{\code{"current"}, or \code{"superseded"} if the university
    has since revised the document.}
  \item{\code{cgpa_from}}{Lowest CGPA the row covers.}
  \item{\code{multiplier}, \code{offset}}{Percentage = multiplier * CGPA + offset.}
  \item{\code{rounding}}{\code{"up"} if the rule rounds up to a whole number,
    otherwise \code{"none"}.}
  \item{\code{quote}}{The wording of the document. Dashes and multiplication signs
    are written with plain keyboard characters.}
  \item{\code{document}, \code{source_url}}{The document and the address it was
    read from. Some copies are hosted by an affiliated college.}
  \item{\code{checked}}{Date the document was read, as year-month-day.}
  \item{\code{note}}{Limits of the rule, or empty.}
}
}
\details{
Rules can differ by programme and by year of admission. A university without a
row either has no rule or has none that could be confirmed in a document.
}
\source{The documents listed in the \code{document} and \code{source_url} columns,
collected by Knwdle, \url{https://knwdle.com}.}
\examples{
unique(cgpa_rules[c("rule", "applies_to")])
subset(cgpa_rules, rule == "mumbai", c(cgpa_from, multiplier, offset))
}
\keyword{datasets}
