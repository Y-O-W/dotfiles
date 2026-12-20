# frozen_string_literal: true

require "test_helper"
require "viewer_page"

# Spec: openspec "eval-review-viewer", grading and benchmark values.
class ViewerEscapingTest < Minitest::Test
  include ViewerPage

  HOSTILE = '<img src=x onerror=alert(1)> " onmouseover="alert(1)'

  SCRIPT = <<~'JS'
    const data = JSON.parse(process.argv[2]);
    eval(extract("escapeHtml") + extract("renderGrades") + extract("renderBenchmark")
      + "; var EMBEDDED_DATA = data; renderGrades({ grading: data.grading }); renderBenchmark();");
    console.log(JSON.stringify([byId["grades-content"].innerHTML, byId["benchmark-content"].innerHTML]));
  JS

  def test_no_grading_or_benchmark_value_adds_an_element_or_attribute
    grades, benchmark = run_page(SCRIPT, JSON.generate(grading: grading, benchmark: benchmark_data))

    [grades, benchmark].each do |html|
      refute_match(/<img/i, html)
      refute_match(/" onmouseover="/i, html)
      assert_includes html, "&lt;img src=x"
    end
  end

  private

  def expectations
    [{ text: HOSTILE, passed: true, evidence: HOSTILE }]
  end

  def grading
    { summary: { pass_rate: 1, passed: HOSTILE, failed: HOSTILE, total: HOSTILE }, expectations: expectations }
  end

  def benchmark_data
    stat = { mean: 1, stddev: 0 }
    result = { pass_rate: 1, passed: HOSTILE, total: HOSTILE, time_seconds: 1, errors: 1 }
    run = { eval_id: HOSTILE, eval_name: HOSTILE, configuration: HOSTILE, run_number: HOSTILE,
            result: result, expectations: expectations }
    {
      metadata: { skill_name: HOSTILE, timestamp: HOSTILE, evals_run: [HOSTILE], runs_per_configuration: HOSTILE },
      run_summary: {
        HOSTILE => { pass_rate: stat, time_seconds: stat, tokens: stat },
        delta: { pass_rate: HOSTILE, time_seconds: HOSTILE, tokens: HOSTILE }
      },
      runs: [run, run.merge(result: result.merge(errors: HOSTILE))],
      notes: [HOSTILE]
    }
  end
end
