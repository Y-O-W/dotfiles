# frozen_string_literal: true

require "json"
require "sandbox"

# Runs single functions of the eval viewer page in node, against a stand-in for `document`.
module ViewerPage
  include Sandbox

  PAGE = File.join(Sandbox::ROOT, "home/private_dot_claude/skills/skill-creator-plus/eval-viewer/viewer.html")

  PRELUDE = <<~'JS'
    const fs = require("fs");
    const page = fs.readFileSync(process.argv[1], "utf8");
    const extract = (name) =>
      page.match(new RegExp("^    function " + name + "\\([\\s\\S]*?^    \\}$", "m"))[0];
    const element = () => {
      const el = { innerHTML: "", style: {}, children: [], classList: { add() {}, remove() {} } };
      el.appendChild = (child) => el.children.push(child);
      // As a browser serialises a text node: quotes stay as they are.
      Object.defineProperty(el, "textContent", {
        set: (text) => { el.innerHTML = String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); },
      });
      return el;
    };
    const byId = {};
    const document = { createElement: element, getElementById: (id) => (byId[id] ||= element()) };
  JS

  private

  def run_page(script, *args)
    output, status = run_in(@dir, "node", "-e", PRELUDE + script, PAGE, *args)
    assert status.success?, output
    JSON.parse(output)
  end
end
