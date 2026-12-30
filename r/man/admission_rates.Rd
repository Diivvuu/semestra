\name{admission_rates}
\alias{admission_rates}
\title{Early Decision and Other Admission Rates}
\description{
Splits admission counts into Early Decision applicants and everyone else. A
published overall rate mixes both groups.
}
\usage{
admission_rates(ed_applicants, ed_admitted, all_applicants, all_admitted)
}
\arguments{
  \item{ed_applicants, ed_admitted}{Early Decision applicants and admitted
    students.}
  \item{all_applicants, all_admitted}{All first-year applicants and admitted
    students, including Early Decision.}
}
\details{
Colleges count deferred Early Decision applicants in different ways, so
\code{other_rate} is an estimate. A higher Early Decision rate does not show that
applying early raises the chances of one student: early applicants often include
recruited athletes and others whom a college already wants.
}
\value{
A data frame of proportions from 0 to 1: \code{ed_rate}, \code{other_rate},
\code{overall_rate}, and \code{ed_share}, the share of admitted students who came
from Early Decision.
}
\seealso{\code{\link{early_decision}}}
\examples{
rates <- with(early_decision, admission_rates(
  ed_applicants, ed_admitted, all_applicants, all_admitted))
summary(rates)
head(cbind(early_decision["college"], round(100 * rates, 1)))
}
