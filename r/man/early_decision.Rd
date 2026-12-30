\name{early_decision}
\alias{early_decision}
\docType{data}
\title{Early Decision Admissions at 54 Colleges in the United States}
\description{
Early Decision and overall first-year admission counts, read from the Common Data
Set that each college publishes.
}
\usage{early_decision}
\format{
A data frame with 54 rows and 8 columns.
\describe{
  \item{\code{unitid}}{College number of the US Department of Education.}
  \item{\code{college}}{Name of the college.}
  \item{\code{cds_edition}}{Edition of the Common Data Set, mostly 2025-26.}
  \item{\code{ed_applicants}, \code{ed_admitted}}{Early Decision counts, question
    C21.}
  \item{\code{all_applicants}, \code{all_admitted}}{All first-year counts, question
    C1. They include Early Decision.}
  \item{\code{source_url}}{The document, or the page of the college that lists it.}
}
}
\details{
This is not a random sample. It covers colleges that offer Early Decision and
publish the counts.
}
\source{The Common Data Set of each college, collected by Knwdle,
\url{https://knwdle.com}.}
\seealso{\code{\link{admission_rates}}}
\examples{
table(early_decision$cds_edition)
}
\keyword{datasets}
