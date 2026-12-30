\name{gpa}
\alias{gpa}
\alias{gpa_by_term}
\alias{grade_points}
\title{Credit-Weighted Grade Point Average}
\description{
\code{gpa} averages grades weighted by credits. \code{gpa_by_term} gives one row
for each term, with the cumulative average so far. \code{grade_points} looks up
the points of each grade.
}
\usage{
gpa(grades, credits = 1, scale = "us")

gpa_by_term(term, grades, credits = 1, scale = "us")

grade_points(grades, scale = "us")
}
\arguments{
  \item{grades}{Character vector of grades. Use \code{NA} or \code{""} for a
    course without a grade yet.}
  \item{credits}{Credits of each course, or one value for all.}
  \item{scale}{Name of a scale in \code{\link{grade_scales}}, or a named numeric
    vector such as \code{c(HD = 7, D = 6, Pass = NA)}. Grades with \code{NA}
    points are valid but are left out of the average.}
  \item{term}{Term of each course. Terms are kept in the order in which they
    first appear.}
}
\details{
A grade that is not in the scale is an error, so a typing mistake cannot change
an average unnoticed. The cumulative average is weighted by credits, so it can
differ from the plain average of the term averages.
}
\value{
\code{gpa} returns one number, or \code{NA} if no course counts.
\code{grade_points} returns a numeric vector as long as \code{grades}.
\code{gpa_by_term} returns a data frame with the columns \code{term},
\code{credits} (all credits of the term), \code{gpa_credits} (credits that count
in the average), \code{gpa} and \code{cgpa}.
}
\seealso{\code{\link{gpa_needed}}, \code{\link{cgpa_to_percentage}}}
\examples{
gpa(c("A-", "B+", "A", "P"), credits = c(4, 4, 3, 1))

courses <- data.frame(
  term = c("Fall", "Fall", "Fall", "Spring", "Spring"),
  grade = c("A-", "B+", "A", "B", "A"),
  credits = c(4, 4, 3, 4, 3)
)
with(courses, gpa_by_term(term, grade, credits))

# A custom scale
gpa(c("HD", "D", "Pass"), scale = c(HD = 7, D = 6, Pass = NA))
}
