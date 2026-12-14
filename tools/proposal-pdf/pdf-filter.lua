-- pdf-filter.lua: prepares docs/research-proposal.md for the print (PDF) edition.
--
--  * Renders each ```mermaid code block to inline SVG with Mermaid CLI.
--  * Joins a diagram with the italic "Figure N." caption that follows it.
--  * Marks the references list so the stylesheet can set it as a bibliography.
--
-- Environment (set by build.sh):
--   MMDC              command that runs Mermaid CLI (for example "npx --yes @mermaid-js/mermaid-cli@12.2.0")
--   MERMAID_CONFIG    path to mermaid-config.json (print theme)
--   PUPPETEER_CONFIG  path to a Puppeteer config that points at a local Chrome
--   DIAGRAM_DIR       scratch directory for intermediate .mmd and .svg files

local mmdc = os.getenv("MMDC") or "mmdc"
local mermaid_config = os.getenv("MERMAID_CONFIG")
local puppeteer_config = os.getenv("PUPPETEER_CONFIG")
local workdir = os.getenv("DIAGRAM_DIR") or "."
local diagram_count = 0

local function shell_quote(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function render_mermaid(code)
  diagram_count = diagram_count + 1
  local id = "proposal-figure-" .. diagram_count
  local input = workdir .. "/" .. id .. ".mmd"
  local output = workdir .. "/" .. id .. ".svg"
  local f = assert(io.open(input, "w"))
  f:write(code)
  f:close()
  local cmd = mmdc .. " -q -i " .. shell_quote(input) .. " -o " .. shell_quote(output)
    .. " -b transparent -I " .. id
  if mermaid_config then cmd = cmd .. " -c " .. shell_quote(mermaid_config) end
  if puppeteer_config then cmd = cmd .. " -p " .. shell_quote(puppeteer_config) end
  if not os.execute(cmd) then
    error("Mermaid CLI failed to render diagram " .. diagram_count)
  end
  local s = assert(io.open(output, "r"))
  local svg = s:read("a")
  s:close()
  return svg
end

local function is_caption(block)
  if not block or block.t ~= "Para" then return false end
  local first = block.content[1]
  return first ~= nil and first.t == "Emph"
    and pandoc.utils.stringify(first):match("^Figure %d+%.") ~= nil
end

local function caption_html(block)
  local html = pandoc.write(pandoc.Pandoc({ pandoc.Plain(block.content[1].content) }), "html")
  return (html:gsub("^Figure (%d+)%.", "<strong>Figure %1.</strong>"))
end

function Pandoc(doc)
  local out = pandoc.List()
  local blocks = doc.blocks
  local in_references = false
  local i = 1
  while i <= #blocks do
    local b = blocks[i]
    if b.t == "CodeBlock" and b.classes:includes("mermaid") then
      local html = '<figure class="diagram">' .. render_mermaid(b.text)
      if is_caption(blocks[i + 1]) then
        html = html .. "<figcaption>" .. caption_html(blocks[i + 1]) .. "</figcaption>"
        i = i + 1
      end
      out:insert(pandoc.RawBlock("html", html .. "</figure>"))
    elseif b.t == "Header" then
      in_references = (b.identifier == "16-references")
      out:insert(b)
    elseif in_references and b.t == "BulletList" then
      out:insert(pandoc.Div({ b }, pandoc.Attr("", { "references" })))
    else
      out:insert(b)
    end
    i = i + 1
  end
  doc.blocks = out
  return doc
end
