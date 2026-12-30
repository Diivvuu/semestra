\name{grade_scales}
\alias{grade_scales}
\docType{data}
\title{Grade Scales}
\description{Points for each grade on two common scales.}
\usage{grade_scales}
\format{
A data frame with one row for each grade.
\describe{
  \item{\code{scale}}{\code{"us"} is the common 4.0 scale of the United States,
    where A+ counts as 4.0. \code{"ten_point"} is a 10-point scale common at
    Indian universities, from O (10) to F (0).}
  \item{\code{grade}}{The grade as text.}
  \item{\code{points}}{Points of the grade. Grades with \code{NA} points, such as
    P and W on the \code{us} scale, are valid but do not count in an average.}
}
}
\details{Schools differ, so check your own scale and pass it to
\code{\link{gpa}} if needed.}
\examples{
subset(grade_scales, scale == "ten_point")
}
\keyword{datasets}
