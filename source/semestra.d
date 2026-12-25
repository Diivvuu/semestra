/**
 * Credit-weighted GPA and CGPA with custom grade scales.
 *
 * Nothing is rounded: schools round at different points, and rounding each
 * semester before averaging changes the result.
 */
module semestra;

import std.exception : enforce;
import std.math : isFinite;
import std.typecons : Nullable, nullable;

/// Letter grade to grade points. A null value is a valid grade that is left
/// out of averages, for example a pass or a withdrawal.
alias Scale = Nullable!double[string];

/// The common US 4.0 scale. "A+" is worth 4.0; "P", "W" and "IP" are not averaged.
Scale usScale() @safe pure
{
    Scale s;
    foreach (letter, points; [
        "A+": 4.0, "A": 4.0, "A-": 3.7, "B+": 3.3, "B": 3.0, "B-": 2.7,
        "C+": 2.3, "C": 2.0, "C-": 1.7, "D+": 1.3, "D": 1.0, "D-": 0.7, "F": 0.0
    ])
        s[letter] = nullable(points);
    foreach (letter; ["P", "W", "IP"])
        s[letter] = Nullable!double.init;
    return s;
}

/// A 10-point scale common at Indian universities. Here "P" is a pass worth 4.
Scale tenPointScale() @safe pure
{
    Scale s;
    foreach (letter, points; [
        "O": 10.0, "A+": 9.0, "A": 8.0, "B+": 7.0, "B": 6.0, "C": 5.0,
        "P": 4.0, "F": 0.0, "Ab": 0.0
    ])
        s[letter] = nullable(points);
    s["W"] = Nullable!double.init;
    return s;
}

/// A course with its credits and letter grade.
struct Course
{
    string title;
    double credits;
    string grade;
}

/**
 * Credit-weighted average, or null if no course counts.
 *
 * For a cumulative GPA pass the courses of every semester together.
 *
 * Throws: Exception if a grade is not in the scale or credits are invalid. An
 * unknown grade is never treated as zero.
 */
Nullable!double gpa(const Course[] courses, const Scale scale) @safe pure
{
    double credits = 0, points = 0;
    foreach (c; courses)
    {
        enforce(c.credits.isFinite && c.credits >= 0, "invalid credits for " ~ c.title);
        const found = c.grade in scale;
        enforce(found !is null, "grade \"" ~ c.grade ~ "\" is not in the scale");
        if (found.isNull)
            continue;
        credits += c.credits;
        points += c.credits * found.get;
    }
    return credits > 0 ? nullable(points / credits) : Nullable!double.init;
}

/// The average needed over `nextCredits` to move `current` to `target`. It can
/// be above the top of your scale, which means the target is out of reach.
double needed(double current, double credits, double target, double nextCredits) @safe pure
{
    enforce(nextCredits > 0, "nextCredits must be above 0");
    return (target * (credits + nextCredits) - current * credits) / nextCredits;
}

///
@safe unittest
{
    import std.math : isClose;

    const fall = [
        Course("Calculus I", 4, "A-"), Course("General Chemistry", 4, "B+"),
        Course("Academic Writing", 3, "A"), Course("First-Year Seminar", 1, "P")
    ];
    const spring = [Course("Calculus II", 4, "B"), Course("World History", 3, "A")];

    assert(gpa(fall, usScale).get.isClose(40.0 / 11));
    assert(gpa(fall ~ spring, usScale).get.isClose(64.0 / 18));
    assert(needed(2.8, 60, 3.0, 15).isClose(3.8));
}

@safe unittest
{
    import std.exception : assertThrown;

    assert(gpa([], usScale).isNull);
    assert(gpa([Course("Lab", 3, "P")], usScale).isNull);
    assert(gpa([Course("Maths", 3, "O"), Course("Art", 1, "Ab")], tenPointScale).get == 7.5);
    assertThrown(gpa([Course("Maths", 3, "Z")], usScale));
    assertThrown(gpa([Course("Maths", -1, "A")], usScale));
}
