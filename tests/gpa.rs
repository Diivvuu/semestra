use semestra::*;

#[test]
fn weights_by_credits_across_semesters() {
    let s = Scale::us();
    let fall = vec![Course::graded("a", 4.0, "A-"), Course::graded("b", 4.0, "B+"), Course::graded("c", 3.0, "A"), Course::graded("d", 1.0, "P")];
    let spring = vec![Course::graded("e", 4.0, "B"), Course::graded("f", 3.0, "A")];
    assert!((gpa(&fall, &s).unwrap().unwrap() - 40.0 / 11.0).abs() < 1e-9);
    let all = [fall, spring].concat();
    assert!((gpa(&all, &s).unwrap().unwrap() - 64.0 / 18.0).abs() < 1e-9);
}

#[test]
fn ungraded_courses_do_not_count_as_zero() {
    let s = Scale::us();
    assert_eq!(gpa(&[], &s), Ok(None));
    assert_eq!(gpa(&[Course::graded("p", 3.0, "P")], &s), Ok(None));
    let c = [Course::new("a", 3.0, Grade::Points(8.2)), Course::new("b", 3.0, Grade::Pending)];
    assert_eq!(gpa(&c, &s), Ok(Some(8.2)));
}

#[test]
fn bad_input_is_an_error() {
    let s = Scale::ten_point();
    assert_eq!(gpa(&[Course::graded("a", 3.0, "Z")], &s), Err(Error::UnknownGrade("Z".into())));
    assert_eq!(gpa(&[Course::graded("a", -3.0, "A")], &s), Err(Error::InvalidNumber(-3.0)));
}

#[test]
fn custom_scale_and_target() {
    let s = Scale::new([("HD", Some(7.0)), ("D", Some(6.0))]);
    assert_eq!(gpa(&[Course::graded("a", 1.0, "HD"), Course::graded("b", 1.0, "D")], &s), Ok(Some(6.5)));
    assert!((needed(2.8, 60.0, 3.0, 15.0).unwrap() - 3.8).abs() < 1e-9);
    assert_eq!(needed(2.8, 60.0, 3.0, 0.0), None);
}

#[test]
fn readme_example() {
    let courses = [Course::graded("Calculus I", 4.0, "A-"), Course::graded("General Chemistry", 4.0, "B+")];
    assert_eq!(gpa(&courses, &Scale::us()).unwrap(), Some(3.5));
}
