\name{cgpa_to_percentage}
\alias{cgpa_to_percentage}
\alias{percentage_to_cgpa}
\title{Convert a CGPA to a Percentage and Back}
\description{
Applies the published conversion rule of a university to a cumulative grade point
average (CGPA) on a 10-point scale, or finds the CGPA that a percentage needs.
}
\usage{
cgpa_to_percentage(cgpa, rule)

percentage_to_cgpa(percentage, rule, digits = 2)
}
\arguments{
  \item{cgpa}{Numeric vector of averages from 0 to 10.}
  \item{percentage}{Numeric vector of percentages.}
  \item{rule}{One rule name from \code{\link{cgpa_rules}}, such as
    \code{"vtu_2022"}.}
  \item{digits}{Decimals of the CGPA, from 0 to 4.}
}
\details{
There is no default rule, because the same CGPA gives different percentages at
different universities, and sometimes for different years at one university.
Check \code{applies_to} in \code{\link{cgpa_rules}} before using a result on a
form. For an official percentage, ask the university.

A result below zero is returned as zero.
}
\value{
\code{cgpa_to_percentage} returns the percentages. They are only rounded if the
rule asks for it. \code{percentage_to_cgpa} returns the lowest CGPA, at the given
number of decimals, whose percentage is at least \code{percentage}, or \code{NA}
if a CGPA of 10 is not enough.
}
\examples{
cgpa_to_percentage(8.2, "vtu_2022")
cgpa_to_percentage(8.2, "vtu_2021")

# The same CGPA under every rule
rules <- unique(cgpa_rules$rule)
sort(sapply(rules, function(r) cgpa_to_percentage(8, r)))

percentage_to_cgpa(60, "makaut")
}
