# semestra

Credit-weighted GPA and CGPA with custom grade scales. A Rust library and command line tool, and the same library for D.

It keeps courses without a grade, passes and withdrawals out of the average, refuses grades that are not in your scale instead of counting them as zero, and never rounds between steps.

## Command line

```sh
cargo install semestra
```

Write one course per line as `title, credits, grade`. A line that starts with `#` starts a semester.

```text
# Fall 2025
Calculus I, 4, A-
General Chemistry, 4, B+
Academic Writing, 3, A
First-Year Seminar, 1, P
# Spring 2026
Calculus II, 4, B
World History, 3, A
```

```console
$ semestra grades.csv
Fall 2025: 3.64
Spring 2026: 3.43
Cumulative: 3.56

$ semestra needed 2.8 60 3.0 15
3.80
```

The second command asks: with a 2.8 after 60 credits, what average do I need over the next 15 credits to reach 3.0? Use `--ten-point` for a 10-point scale common at Indian universities.

## Rust

```rust
use semestra::{gpa, Course, Scale};

let courses = [
    Course::graded("Calculus I", 4.0, "A-"),
    Course::graded("General Chemistry", 4.0, "B+"),
];
let result = gpa(&courses, &Scale::us()).unwrap();
assert_eq!(result, Some(3.5));

let scale = Scale::new([("HD", Some(7.0)), ("D", Some(6.0)), ("Pass", None)]);
```

## D

```d
import semestra;

auto result = gpa([Course("Calculus I", 4, "A-")], usScale);
```

## Scales

`us` is the common 4.0 scale, where `A+` counts as 4.0. `ten_point` runs from `O` (10) to `F` (0). Schools differ, so check yours and pass your own scale if needed.

The [r](r) folder has an R package that also converts CGPA to percentage with the quoted rules of 17 Indian universities. The [latex](latex) folder has a LaTeX package that prints grade tables with the same maths. There is also a [version for Typst documents](https://github.com/typst/packages/pull/6797).

## License

MIT. Maintained by [Knwdle](https://knwdle.com), where you can use the same maths in the browser: [cumulative GPA calculator](https://knwdle.com/tools/cumulative-gpa-calculator). Written with an AI agent and tested.
