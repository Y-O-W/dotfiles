# frozen_string_literal: true

require "test_helper"
require "viewer_page"
require "digest"
require "open-uri"

# Spec: openspec "eval-review-viewer", spreadsheet preview.
class ViewerSpreadsheetTest < Minitest::Test
  include ViewerPage

  SCRIPT = <<~'JS'
    const XLSX = require(process.argv[2]);
    const ws = XLSX.utils.aoa_to_sheet([["wide", null, "script link"], ["RICH", "data link", 3]]);
    ws["!merges"] = [XLSX.utils.decode_range("A1:B1")];
    ws.C1.l = { Target: "javascript:alert(1)" };
    ws.B2.l = { Target: "data:text/html,x" };
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, "s");
    const zip = XLSX.CFB.read(XLSX.write(wb, { type: "buffer", bookType: "xlsx", bookSST: true }), { type: "buffer" });
    // Rich text has its own HTML form in SheetJS; the library cannot write it, so put it into the file.
    const sst = XLSX.CFB.find(zip, "/xl/sharedStrings.xml");
    const xml = Buffer.from(sst.content).toString().replace("<si><t>RICH</t></si>",
      "<si><r><rPr><b/></rPr><t>&lt;img src=y onerror=alert(1)&gt;</t></r></si>");
    sst.content = Buffer.from(xml);
    sst.size = sst.content.length;
    const b64 = Buffer.from(XLSX.CFB.write(zip, { type: "buffer", fileType: "zip" })).toString("base64");

    const container = element();
    eval(extract("renderXlsx") + "; renderXlsx(container, b64);");
    console.log(JSON.stringify(container.innerHTML + container.children.map((child) => child.innerHTML).join("")));
  JS

  def test_preview_holds_only_text_and_table_layout
    html = run_page(SCRIPT, sheetjs)

    refute_includes html, "<img"
    refute_includes html, "<a "
    assert_includes html, "&lt;img src=y onerror=alert(1)&gt;"
    assert_includes html, "script link"
    assert_includes html, 'colspan="2"'
    assert_match(/>3</, html)
  end

  private

  # The library the page loads, checked against the page's integrity hash before it runs.
  # Cached in the temporary directory, so only the first run needs the network.
  def sheetjs
    url, hash = File.read(PAGE).match(%r{src="(https://cdn\.sheetjs\.com/[^"]+)" integrity="sha384-([^"]+)"}).captures
    cache = File.join(Dir.tmpdir, "sheetjs-#{Digest::SHA256.hexdigest(hash)}.js")
    File.binwrite(cache, URI.parse(url).open("rb", &:read)) unless File.file?(cache)
    assert_equal hash, Digest::SHA384.base64digest(File.binread(cache)), "SheetJS does not match its hash"
    cache
  end
end
