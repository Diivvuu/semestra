//! Credit-weighted GPA and CGPA with custom grade scales.
//!
//! ```
//! use semestra::{gpa, Course, Scale};
//!
//! let scale = Scale::us();
//! let courses = [
//!     Course::graded("Calculus I", 4.0, "A-"),
//!     Course::graded("General Chemistry", 4.0, "B+"),
//!     Course::graded("Academic Writing", 3.0, "A"),
//!     Course::graded("First-Year Seminar", 1.0, "P"), // shown, not averaged
//! ];
//! let result = gpa(&courses, &scale).unwrap().unwrap();
//! assert_eq!(format!("{result:.2}"), "3.64");
//! ```
//!
//! Nothing is rounded for you: schools round at different points, and rounding
//! each semester before averaging changes the result.
//!
//! Maintained by [Knwdle](https://knwdle.com).

use std::collections::BTreeMap;
use std::fmt;

/// Maps letter grades to grade points. A letter mapped to `None` is valid but
/// left out of averages, for example a pass or a withdrawal.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Scale(BTreeMap<String, Option<f64>>);

impl Scale {
    /// Builds a scale from `(letter, points)` pairs.
    pub fn new<'a>(grades: impl IntoIterator<Item = (&'a str, Option<f64>)>) -> Self {
        Scale(grades.into_iter().map(|(k, v)| (k.to_string(), v)).collect())
    }

    /// The common US 4.0 scale. `A+` is worth 4.0; `P`, `W` and `IP` are not averaged.
    pub fn us() -> Self {
        Self::new([
            ("A+", Some(4.0)), ("A", Some(4.0)), ("A-", Some(3.7)),
            ("B+", Some(3.3)), ("B", Some(3.0)), ("B-", Some(2.7)),
            ("C+", Some(2.3)), ("C", Some(2.0)), ("C-", Some(1.7)),
            ("D+", Some(1.3)), ("D", Some(1.0)), ("D-", Some(0.7)),
            ("F", Some(0.0)), ("P", None), ("W", None), ("IP", None),
        ])
    }

    /// A 10-point scale common at Indian universities. Here `P` is a pass worth 4.
    pub fn ten_point() -> Self {
        Self::new([
            ("O", Some(10.0)), ("A+", Some(9.0)), ("A", Some(8.0)),
            ("B+", Some(7.0)), ("B", Some(6.0)), ("C", Some(5.0)),
            ("P", Some(4.0)), ("F", Some(0.0)), ("Ab", Some(0.0)), ("W", None),
        ])
    }

    fn points(&self, grade: &Grade) -> Result<Option<f64>, Error> {
        match grade {
            Grade::Points(p) if p.is_finite() && *p >= 0.0 => Ok(Some(*p)),
            Grade::Points(p) => Err(Error::InvalidNumber(*p)),
            Grade::Pending => Ok(None),
            Grade::Letter(l) => self.0.get(l).copied().ok_or_else(|| Error::UnknownGrade(l.clone())),
        }
    }
}

/// The result of a course.
#[derive(Debug, Clone, PartialEq)]
pub enum Grade {
    /// A letter looked up in a [`Scale`].
    Letter(String),
    /// Grade points given directly.
    Points(f64),
    /// No grade yet. Not averaged.
    Pending,
}

/// A course with its credits and grade.
#[derive(Debug, Clone, PartialEq)]
pub struct Course {
    pub title: String,
    pub credits: f64,
    pub grade: Grade,
}

impl Course {
    pub fn new(title: &str, credits: f64, grade: Grade) -> Self {
        Course { title: title.to_string(), credits, grade }
    }

    /// Shorthand for a course with a letter grade.
    pub fn graded(title: &str, credits: f64, letter: &str) -> Self {
        Self::new(title, credits, Grade::Letter(letter.to_string()))
    }
}

/// Why a calculation was refused.
#[derive(Debug, Clone, PartialEq)]
pub enum Error {
    /// The letter is not in the scale. It is never treated as zero.
    UnknownGrade(String),
    /// A credit or point value is negative, infinite or not a number.
    InvalidNumber(f64),
}

impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Error::UnknownGrade(g) => write!(f, "grade \"{g}\" is not in the scale"),
            Error::InvalidNumber(n) => write!(f, "{n} is not a valid number here"),
        }
    }
}

impl std::error::Error for Error {}

/// Credits that count and the credit-weighted points they earned.
fn totals(courses: &[Course], scale: &Scale) -> Result<(f64, f64), Error> {
    let (mut credits, mut points) = (0.0, 0.0);
    for c in courses {
        if !c.credits.is_finite() || c.credits < 0.0 {
            return Err(Error::InvalidNumber(c.credits));
        }
        if let Some(p) = scale.points(&c.grade)? {
            credits += c.credits;
            points += c.credits * p;
        }
    }
    Ok((credits, points))
}

/// Credit-weighted average, or `None` if no course counts.
///
/// For a cumulative GPA pass the courses of every semester together. The plain
/// average of semester GPAs is only right when every semester has equal credits.
pub fn gpa(courses: &[Course], scale: &Scale) -> Result<Option<f64>, Error> {
    let (credits, points) = totals(courses, scale)?;
    Ok((credits > 0.0).then_some(points / credits))
}

/// The average needed over `next_credits` to move `current` to `target`.
///
/// The answer can be above the top of your scale, which means the target is out
/// of reach in that many credits. Returns `None` if `next_credits` is not above 0.
///
/// ```
/// let needed = semestra::needed(2.8, 60.0, 3.0, 15.0).unwrap();
/// assert_eq!(format!("{needed:.2}"), "3.80");
/// ```
pub fn needed(current: f64, credits: f64, target: f64, next_credits: f64) -> Option<f64> {
    (next_credits > 0.0)
        .then_some((target * (credits + next_credits) - current * credits) / next_credits)
}
