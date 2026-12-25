use semestra::{gpa, needed, Course, Grade, Scale};
use std::io::Read;
use std::process::ExitCode;

const HELP: &str = "\
semestra: credit-weighted GPA and CGPA

Usage:
  semestra [--ten-point] [FILE]     GPA of the courses in FILE (or standard input)
  semestra needed CURRENT CREDITS TARGET NEXT_CREDITS
                                    average needed to reach TARGET

Each line of FILE is: title, credits, grade
  Calculus I, 4, A-
  Logic, 3, 3.7        grade points work too
  Lab, 1,              no grade yet, not averaged
A line starting with # starts a semester, for example: # Fall 2025

Made by Knwdle, https://knwdle.com";

fn parse(text: &str) -> Result<Vec<(String, Vec<Course>)>, String> {
    let mut semesters: Vec<(String, Vec<Course>)> = Vec::new();
    for (i, line) in text.lines().enumerate() {
        let line = line.trim();
        if line.is_empty() {
            continue;
        }
        if let Some(name) = line.strip_prefix('#') {
            semesters.push((name.trim().to_string(), Vec::new()));
            continue;
        }
        // Split from the right, so a title may contain commas.
        let mut parts = line.rsplitn(3, ',').map(str::trim);
        let (grade, credits, title) = match (parts.next(), parts.next(), parts.next()) {
            (Some(g), Some(c), Some(t)) => (g, c, t),
            _ => return Err(format!("line {}: expected title, credits, grade", i + 1)),
        };
        let credits = credits
            .parse()
            .map_err(|_| format!("line {}: \"{credits}\" is not a number of credits", i + 1))?;
        let grade = match grade.parse::<f64>() {
            Ok(p) => Grade::Points(p),
            Err(_) if grade.is_empty() => Grade::Pending,
            Err(_) => Grade::Letter(grade.to_string()),
        };
        if semesters.is_empty() {
            semesters.push(("GPA".to_string(), Vec::new()));
        }
        semesters.last_mut().unwrap().1.push(Course::new(title, credits, grade));
    }
    Ok(semesters)
}

fn show(value: Option<f64>) -> String {
    value.map_or("no graded courses".to_string(), |v| format!("{v:.2}"))
}

fn run(args: Vec<String>) -> Result<String, String> {
    if args.iter().any(|a| a == "-h" || a == "--help") {
        return Ok(HELP.to_string());
    }
    if args.first().map(String::as_str) == Some("needed") {
        let n: Vec<f64> = args[1..]
            .iter()
            .map(|a| a.parse().map_err(|_| format!("\"{a}\" is not a number")))
            .collect::<Result<_, _>>()?;
        let [current, credits, target, next] = n[..] else {
            return Err("needed takes 4 numbers, see --help".to_string());
        };
        return needed(current, credits, target, next)
            .map(|v| format!("{v:.2}"))
            .ok_or("NEXT_CREDITS must be above 0".to_string());
    }
    let mut scale = Scale::us();
    let mut file = None;
    for a in args {
        match a.as_str() {
            "--ten-point" => scale = Scale::ten_point(),
            _ if a.starts_with("--") => return Err(format!("unknown option {a}, see --help")),
            _ => file = Some(a),
        }
    }
    let text = match file {
        Some(f) => std::fs::read_to_string(&f).map_err(|e| format!("{f}: {e}"))?,
        None => {
            let mut s = String::new();
            std::io::stdin().read_to_string(&mut s).map_err(|e| e.to_string())?;
            s
        }
    };
    let semesters = parse(&text)?;
    let mut out = Vec::new();
    for (name, courses) in &semesters {
        out.push(format!("{name}: {}", show(gpa(courses, &scale).map_err(|e| e.to_string())?)));
    }
    if semesters.len() > 1 {
        let all: Vec<Course> = semesters.into_iter().flat_map(|s| s.1).collect();
        out.push(format!("Cumulative: {}", show(gpa(&all, &scale).map_err(|e| e.to_string())?)));
    }
    Ok(out.join("\n"))
}

fn main() -> ExitCode {
    match run(std::env::args().skip(1).collect()) {
        Ok(text) => {
            println!("{text}");
            ExitCode::SUCCESS
        }
        Err(message) => {
            eprintln!("semestra: {message}");
            ExitCode::FAILURE
        }
    }
}
