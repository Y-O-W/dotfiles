# frozen_string_literal: true

require "test_helper"
require "sandbox"

# Records the findings and notes of audit(), so it can be restructured safely.
# After a deliberate rule change, record again: RECORD=1 bundle exec ruby -Itest test/feed_audit_test.rb
class FeedAuditTest < Minitest::Test
  include Sandbox

  SCRIPT = File.join(ROOT, "home/private_dot_claude/skills/shopping-feed-audit/scripts/feed_audit.py")
  RECORDED = File.join(ROOT, "test/fixtures/feed_audit.txt")

  # Three runs: the full checks, the reduced ones without taxonomy files, and missing columns.
  DRIVER = <<~PY
    import runpy, sys
    from pathlib import Path
    m = runpy.run_path(sys.argv[1])

    def run(label, path, taxonomy):
        df, _ = m["apply_mapping"](m["load"](Path(path), None, None, None), {})
        nums = {n: m["numeric"](m["col"](df, n)) for n in ("price", "sale_price", "cost_of_goods_sold")}
        english, reverse, version = m["load_taxonomy"]()
        cats = m["categories"](m["col"](df, "google_product_category"), english, reverse) if taxonomy else None
        tables = m["build_enum_tables"]({"condition": {"mint": "new"}})
        issues, notes = m["audit"](df, nums, tables, cats, version)
        print("==", label)
        print(issues.to_csv(index=False), end="")
        for note in notes:
            print("note:", note)

    run("full", "feed.tsv", True)
    run("no taxonomy", "feed.tsv", False)
    run("missing columns", "bare.tsv", True)
  PY

  CODES = %w[
    column-missing missing too-long duplicate too-short excessive-caps promotional-text
    brand-not-in-title brand-late variant-not-in-title no-end-punctuation html same-as-title
    invalid-url not-https placeholder-name shared-image few-images invalid zero no-currency
    decimal-comma not-below-price currency-mismatch invalid-value shared placeholder-value
    unusable-value no-identifier shallow apparel-missing key-detail
  ].freeze

  GTIN = "4006381333931"
  CLEAN = {
    title: "Acme Sturdy Steel Garden Shovel", description: "#{"A sturdy shovel for the garden. " * 20}",
    link: "https://shop.example/p", image_link: "https://shop.example/a.jpg",
    additional_image_link: "https://x/1.jpg,https://x/2.jpg,https://x/3.jpg", availability: "in_stock",
    availability_date: "", price: "19.99 EUR", sale_price: "", brand: "Acme", gtin: "", mpn: "M1",
    identifier_exists: "", condition: "new", gender: "", age_group: "", color: "", size: "",
    google_product_category: "Home & Garden > Lawn & Garden > Gardening", product_type: "Garden > Tools",
    item_group_id: ""
  }.freeze

  ROWS = [
    { id: "ok" },
    { id: "" },
    { id: "dup" }, { id: "dup" },
    { id: "x" * 51 },
    { id: "empty", title: "", description: "", link: "", image_link: "", price: "", brand: "", mpn: "",
      product_type: "", google_product_category: "" },
    { id: "long", title: "Acme #{"long " * 40}", description: "x" * 5001 },
    { id: "short", title: "FREE SHIPPING!!", description: "Free shipping on all <b>shovels</b>" },
    { id: "caps", title: "ACME STURDY STEEL GARDEN SHOVEL XL", description: "ACME STURDY STEEL GARDEN SHOVEL XL" },
    { id: "late", title: "A very long generic title about a garden shovel that goes on and on for ever Acme" },
    { id: "url", link: "ftp://x", image_link: "http://x/no-image.jpg", additional_image_link: "" },
    *(1..4).map { |i| { id: "img#{i}", image_link: "https://shop.example/same.jpg" } },
    { id: "bad", price: "abc", sale_price: "xyz", availability: "maybe", condition: "mint", gender: "robot",
      age_group: "Erwachsene" },
    { id: "zero", price: "0", sale_price: "5.00 USD" },
    { id: "comma", price: "12,50 EUR", sale_price: "13.00 USD" },
    { id: "pre", availability: "preorder" },
    { id: "gtin1", gtin: GTIN }, { id: "gtin2", gtin: GTIN }, { id: "gtin3", gtin: "ABC" },
    { id: "noid", mpn: "", brand: "generic", color: "multicolor", product_type: "Garden" },
    { id: "cat", google_product_category: "nonsense" },
    { id: "cat2", google_product_category: "166" },
    { id: "shirt", google_product_category: "Apparel & Accessories > Clothing > Shirts & Tops" },
    { id: "var", item_group_id: "g1", color: "Red", size: "XL" },
    { id: "oil", google_product_category: "Vehicles & Parts > Vehicle Parts & Accessories > " \
                                         "Vehicle Maintenance, Care & Decor > Vehicle Fluids > Vehicle Motor Oil" }
  ].freeze

  def test_findings_and_notes_are_unchanged
    output = audit

    CODES.each { |code| assert_includes output, ",#{code},", "the fixture does not produce #{code}" }
    File.write(RECORDED, output) if ENV["RECORD"]
    assert_equal File.read(RECORDED, encoding: "UTF-8"), output
  end

  private

  def audit
    columns = [:id, *CLEAN.keys]
    rows = ROWS.map { |row| CLEAN.merge(row).values_at(*columns) }
    write(File.join(@dir, "feed.tsv"), [columns, *rows].map { |row| "#{row.join("\t")}\n" }.join)
    write(File.join(@dir, "bare.tsv"), "id\tbrand\n1\tAcme\n")

    output, status = run_in(@dir, locked_python, "-c", DRIVER, SCRIPT)
    assert status.success?, output
    output.force_encoding(Encoding::UTF_8)
  end

  # The interpreter of the script's own environment, with the versions its lockfile records.
  def locked_python
    cache = { "UV_CACHE_DIR" => uv_cache }
    output, status = run_in(@dir, "uv", "sync", "--quiet", "--locked", "--script", SCRIPT, extra_env: cache)
    assert status.success?, output

    output, status = run_in(@dir, "uv", "python", "find", "--script", SCRIPT, extra_env: cache)
    assert status.success?, output
    output.lines.last.strip
  end

  # The sandbox HOME is empty; without the real cache every run would download pandas.
  def uv_cache
    Open3.capture2("uv", "cache", "dir").first.strip
  end
end
