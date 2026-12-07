use massar_moyenne::*;
use std::process::exit;

const HELP: &str = "massar-moyenne: unofficial Moroccan grade (moyenne) calculator. Offline.

  massar-moyenne subject 12 15.5 9            mean of one subject's tests
  massar-moyenne weighted 14:7 12.5:5 9:3     weighted average, grade:coefficient
  massar-moyenne year 11.25 13.5              annual average from two semesters
  massar-moyenne bac 11 13.5 15               bac average: national regional continuous
  massar-moyenne need 8.5 12 [--target 12]    national-exam average you still need
  massar-moyenne mention 14.2                 mention for an average
  massar-moyenne code G123456789              check a Code Massar format (never sent anywhere)
  massar-moyenne holidays YYYY-MM-DD          current or next school break 2026-2027

Not affiliated with the Ministry of National Education. Never type a password here.";

fn num(s: &str) -> Result<f64, Error> {
    s.replace(',', ".").parse::<f64>().map_err(|_| Error(format!("not a number: {s}")))
}
fn arg(a: &[String], i: usize) -> Result<f64, Error> {
    num(a.get(i).map(String::as_str).unwrap_or(""))
}
fn mline(avg: f64) -> Result<String, Error> {
    let m = mention(avg)?;
    Ok(format!("{} | {} | {}", m.fr, m.ar, m.en))
}

fn run(mut a: Vec<String>) -> Result<String, Error> {
    if a.is_empty() {
        return Ok(HELP.into());
    }
    let cmd = a.remove(0);
    let mut target = 10.0;
    if let Some(i) = a.iter().position(|x| x == "--target") {
        target = arg(&a, i + 1)?;
        a.drain(i..(i + 2).min(a.len()));
    }
    Ok(match cmd.as_str() {
        "subject" => {
            let v: Result<Vec<f64>, _> = a.iter().map(|s| num(s)).collect();
            format!("Subject average: {:.2}/20", subject_average(&v?)?)
        }
        "weighted" => {
            let mut items = Vec::new();
            for s in &a {
                let mut it = s.split(':');
                let g = num(it.next().unwrap_or(""))?;
                let c = it.next().map(num).transpose()?.unwrap_or(1.0);
                items.push((g, c));
            }
            let v = weighted_average(&items)?;
            format!("Weighted average: {v:.2}/20\nMention: {}", mline(v)?)
        }
        "year" => {
            let v = year_average(arg(&a, 0)?, arg(&a, 1)?)?;
            format!("Annual average: {v:.2}/20\nMention: {}", mline(v)?)
        }
        "bac" => {
            let v = bac_average(arg(&a, 0)?, arg(&a, 1)?, arg(&a, 2)?)?;
            format!("Bac average (50% national + 25% regional + 25% continuous): {v:.2}/20\nMention: {}", mline(v)?)
        }
        "need" => {
            let r = required_national(Some(target), arg(&a, 0)?, arg(&a, 1)?)?;
            match r.status {
                Status::Secured => format!("Target {target}/20 is already secured by the regional and continuous marks."),
                Status::Impossible => format!("Target {target}/20 needs {:.2}/20 on the national exam: not reachable.", r.value),
                Status::Reachable => format!("To reach {target}/20 you need at least {:.2}/20 on the national exam.", r.value),
            }
        }
        "mention" => mline(arg(&a, 0)?)?,
        "code" => {
            let c = check_massar_code(&a.join(" "));
            let mut s = format!(
                "{}: {}",
                if c.valid { "Format OK" } else { "Format not valid" },
                if c.normalized.is_empty() { "(empty)" } else { &c.normalized }
            );
            if !c.problems.is_empty() {
                s += &format!("\nNotes: {}", c.problems.join(", "));
            }
            s + "\nFormat check only; it cannot tell whether a code exists."
        }
        "holidays" => match next_break(a.first().map(String::as_str).unwrap_or(""))? {
            Some((cur, e)) => format!("{}: {} | {} ({} to {})", if cur { "Now" } else { "Next" }, e.fr, e.ar, e.start, e.end),
            None => "No more breaks in the 2026-2027 calendar.".into(),
        },
        _ => HELP.into(),
    })
}

fn main() {
    match run(std::env::args().skip(1).collect()) {
        Ok(s) => println!("{s}"),
        Err(e) => {
            eprintln!("Error: {e}");
            exit(1);
        }
    }
}
