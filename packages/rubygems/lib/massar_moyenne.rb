# frozen_string_literal: true

require "date"
require_relative "massar_moyenne/version"

# Unofficial Moroccan grade (moyenne) calculator. Offline; see packages/SPEC.md.
module MassarMoyenne
  MAX = 2000

  MENTIONS = [
    { key: "ajourne", min: 0, fr: "Non admis", ar: "غير ناجح", en: "Not passed" },
    { key: "passable", min: 10, fr: "Passable", ar: "مقبول", en: "Pass" },
    { key: "assez_bien", min: 12, fr: "Assez bien", ar: "مستحسن", en: "Fairly good" },
    { key: "bien", min: 14, fr: "Bien", ar: "حسن", en: "Good" },
    { key: "tres_bien", min: 16, fr: "Très bien", ar: "حسن جدا", en: "Very good" }
  ].freeze

  CALENDAR = [
    ["break-1", "break", "2026-10-18", "2026-10-25", "الفترة البينية الأولى", "1ère période de vacances"],
    ["unity-day", "holiday", "2026-10-31", "2026-10-31", "عيد الوحدة", "Fête de l'Unité"],
    ["green-march", "holiday", "2026-11-06", "2026-11-06", "ذكرى المسيرة الخضراء", "Marche Verte"],
    ["independence", "holiday", "2026-11-18", "2026-11-18", "عيد الاستقلال", "Fête de l'Indépendance"],
    ["break-2", "break", "2026-12-06", "2026-12-13", "الفترة البينية الثانية", "2ème période de vacances"],
    ["new-year", "holiday", "2027-01-01", "2027-01-01", "رأس السنة الميلادية", "Nouvel An"],
    ["independence-manifesto", "holiday", "2027-01-11", "2027-01-11", "ذكرى تقديم وثيقة الاستقلال", "Manifeste de l'Indépendance"],
    ["amazigh-new-year", "holiday", "2027-01-14", "2027-01-14", "رأس السنة الأمازيغية", "Nouvel An amazigh"],
    ["mid-year", "break", "2027-01-24", "2027-01-31", "عطلة منتصف السنة الدراسية", "Vacances de mi-année"],
    ["break-3", "break", "2027-03-21", "2027-03-28", "الفترة البينية الثالثة", "3ème période de vacances"],
    ["labour-day", "holiday", "2027-05-01", "2027-05-01", "عيد الشغل", "Fête du Travail"],
    ["break-4", "break", "2027-05-09", "2027-05-16", "الفترة البينية الرابعة", "4ème période de vacances"]
  ].map { |r| %i[key type start end ar fr].zip(r).to_h.freeze }.freeze

  module_function

  def hundredths(x, what)
    x = Float(x.to_s.strip.tr(",", ".")) if x.is_a?(String)
    raise ArgumentError, "#{what} must be a finite number" unless x.is_a?(Numeric) && x.to_f.finite?

    (x.to_f * 100 + 0.5 + 1e-9).floor
  end

  def grade(x)
    g = hundredths(x, "grade")
    raise ArgumentError, "grade must be between 0 and 20" if g.negative? || g > MAX

    g
  end

  def coef(x)
    c = hundredths(x, "coefficient")
    raise ArgumentError, "coefficient must be greater than 0" unless c.positive?

    c
  end

  def div_half_up(n, d) = (2 * n + d) / (2 * d)
  def div_ceil(n, d) = -((-n) / d)

  def subject_average(marks)
    raise ArgumentError, "at least one mark is required" if marks.nil? || marks.empty?

    div_half_up(marks.sum { |m| grade(m) }, marks.size) / 100.0
  end

  def weighted_average(items)
    raise ArgumentError, "at least one subject is required" if items.nil? || items.empty?

    num = 0
    den = 0
    items.each do |g, c|
      gg = grade(g)
      cc = coef(c)
      num += gg * cc
      den += cc
    end
    div_half_up(num, den) / 100.0
  end

  def year_average(s1, s2) = div_half_up(grade(s1) + grade(s2), 2) / 100.0

  def bac_average(national, regional, continuous)
    div_half_up(2 * grade(national) + grade(regional) + grade(continuous), 4) / 100.0
  end

  def required_national(target, regional, continuous)
    target ||= 10
    n = div_ceil(4 * grade(target) - grade(regional) - grade(continuous), 2)
    return { value: 0, status: "secured" } if n <= 0
    return { value: n / 100.0, status: "impossible" } if n > MAX

    { value: n / 100.0, status: "reachable" }
  end

  def mention(average)
    g = grade(average)
    m = MENTIONS.select { |x| g >= x[:min] * 100 }.last
    m.slice(:key, :fr, :ar, :en)
  end

  def normalize_massar_code(text)
    text.to_s.gsub(/\s+/, "").sub(/@taalim\.ma\z/i, "").upcase
  end

  def check_massar_code(text)
    raw = text.to_s
    normalized = normalize_massar_code(raw)
    return { normalized: "", valid: false, problems: ["empty"] } if normalized.empty?

    problems = []
    problems << "has_spaces" if raw.match?(/\s/)
    problems << "has_domain" if raw.strip.match?(/@taalim\.ma\s*\z/i)
    bare = raw.gsub(/\s+/, "").sub(/@taalim\.ma\z/i, "")
    problems << "lowercase" if bare != bare.upcase
    problems << "first_not_letter" unless normalized.match?(/\A[A-Z]/)
    problems << "wrong_length" if normalized.length != 10
    problems << "non_digit" if normalized[1..].to_s.match?(/[^0-9]/)
    { normalized: normalized, valid: normalized.match?(/\A[A-Z][0-9]{9}\z/), problems: problems }
  end

  def next_break(date = nil)
    d = (date || Date.today)
    d = d.iso8601 if d.is_a?(Date)
    raise ArgumentError, "date must be YYYY-MM-DD" unless d.to_s.match?(/\A\d{4}-\d{2}-\d{2}\z/)

    CALENDAR.each do |e|
      return { status: "current" }.merge(e) if d >= e[:start] && d <= e[:end]
      return { status: "upcoming" }.merge(e) if e[:start] > d
    end
    nil
  end
end
