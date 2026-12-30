\name{gpa_needed}
\alias{gpa_needed}
\title{Average Needed to Reach a Target}
\description{
Works out the average needed over the remaining credits to finish with a target
grade point average.
}
\usage{
gpa_needed(current, credits, target, remaining, max = 4)
}
\arguments{
  \item{current}{Current grade point average.}
  \item{credits}{Credits already counted in it.}
  \item{target}{Average wanted at the end.}
  \item{remaining}{Credits still to come.}
  \item{max}{Highest points on the scale.}
}
\value{
A data frame with the columns \code{needed} and \code{reachable}. A target is not
reachable when it needs more than \code{max}. A negative \code{needed} means the
target is already certain.
}
\examples{
gpa_needed(2.8, 60, target = 3, remaining = 15)
gpa_needed(2.8, 60, target = c(2.9, 3, 3.1), remaining = 15)
}
