# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/massar_moyenne"

class MassarMoyenneTest < Minitest::Test
  M = MassarMoyenne

  def test_averages
    assert_equal 12.17, M.subject_average([12, 15.5, 9])
    assert_equal 12.91, M.weighted_average([[14, 7], [12.5, 5], [9, 3], [16, 2]])
    assert_equal 14.5, M.weighted_average([["14,5", 2]])
    assert_equal 12.38, M.year_average(11.25, 13.5)
    assert_equal 12.63, M.bac_average(11, 13.5, 15)
  end

  def test_required
    assert_equal({ value: 9.75, status: "reachable" }, M.required_national(10, 8.5, 12))
    assert_equal({ value: 7.5, status: "reachable" }, M.required_national(12, 16, 17))
    assert_equal({ value: 0.5, status: "reachable" }, M.required_national(10, 19, 20))
    assert_equal({ value: 0, status: "secured" }, M.required_national(8, 20, 20))
    assert_equal({ value: 26.0, status: "impossible" }, M.required_national(18, 10, 10))
  end

  def test_mention
    assert_equal "ajourne", M.mention(9.99)[:key]
    assert_equal "assez_bien", M.mention(12)[:key]
    assert_equal "حسن جدا", M.mention(16)[:ar]
  end

  def test_code
    assert_equal({ normalized: "G123456789", valid: true, problems: %w[has_spaces has_domain lowercase] },
                 M.check_massar_code(" g123456789@taalim.ma "))
    assert_equal ["wrong_length"], M.check_massar_code("G12345")[:problems]
    refute M.check_massar_code("1234567890")[:valid]
    assert_equal ["empty"], M.check_massar_code("")[:problems]
  end

  def test_calendar
    assert_equal %w[break-2 current], M.next_break("2026-12-07").values_at(:key, :status)
    assert_equal "new-year", M.next_break("2026-12-14")[:key]
    assert_nil M.next_break("2027-06-01")
  end

  def test_errors
    assert_raises(ArgumentError) { M.subject_average([]) }
    assert_raises(ArgumentError) { M.subject_average([21]) }
    assert_raises(ArgumentError) { M.weighted_average([[10, 0]]) }
    assert_raises(ArgumentError) { M.bac_average(Float::NAN, 1, 1) }
  end
end
