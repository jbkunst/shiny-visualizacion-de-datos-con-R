-- A codeblock reads source as text. Range labels are relative to that file.
local function enabled(attrs, name, default)
  local value = attrs[name]
  if value == nil then return default end
  assert(value == "true" or value == "false", name .. " must be true or false")
  return value == "true"
end

-- Single-file Codewindow tab icons, shared with quarto-flipbook.
local icons = {
  r = [=[<svg viewBox="0 0 724 561" style = "height: 1em;"><path d="M361.453,485.937 C162.329,485.937 0.906,377.828 0.906,244.469 C0.906,111.109 162.329,3.000 361.453,3.000 C560.578,3.000 722.000,111.109 722.000,244.469 C722.000,377.828 560.578,485.937 361.453,485.937 ZM416.641,97.406 C265.289,97.406 142.594,171.314 142.594,262.484 C142.594,353.654 265.289,427.562 416.641,427.562 C567.992,427.562 679.687,377.033 679.687,262.484 C679.687,147.971 567.992,97.406 416.641,97.406 Z" fill="#a9a8ad" fill-rule="evenodd"/><path d="M550.000,377.000 C550.000,377.000 571.822,383.585 584.500,390.000 C588.899,392.226 596.510,396.668 602.000,402.500 C607.378,408.212 610.000,414.000 610.000,414.000 L696.000,559.000 L557.000,559.062 L492.000,437.000 C492.000,437.000 478.690,414.131 470.500,407.500 C463.668,401.969 460.755,400.000 454.000,400.000 C449.298,400.000 420.974,400.000 420.974,400.000 L421.000,558.974 L298.000,559.026 L298.000,152.938 L545.000,152.938 C545.000,152.938 657.500,154.967 657.500,262.000 C657.500,369.033 550.000,377.000 550.000,377.000 ZM496.500,241.024 L422.037,240.976 L422.000,310.026 L496.500,310.002 C496.500,310.002 531.000,309.895 531.000,274.877 C531.000,239.155 496.500,241.024 496.500,241.024 Z" fill="rgb(39,109,195)" fill-rule="evenodd"/></svg>]=],
  python = [=[<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" style = "height: 1em; width: 1em;"><g transform="matrix(.1617 0 0 .158089 -107.53764 -81.66187)"><path d="M716.255 544.487c0-13.623 3.653-21.034 23.822-24.563 13.693-2.4 31.25-2.7 47.627 0 12.935 2.135 23.822 11.77 23.822 24.563v44.945c0 13.182-10.57 23.98-23.822 23.98h-47.627c-16.164 0-29.787 13.782-29.787 29.363v21.564h-16.376c-13.852 0-21.917-9.988-25.305-23.964-4.57-18.776-4.376-29.963 0-47.945 3.794-15.687 15.917-23.964 29.77-23.964h65.52v-6h-47.645v-17.98z" fill="#366a96"/><path d="M811.527 688.32c0 13.623-11.823 20.523-23.822 23.964-18.052 5.188-32.54 4.394-47.627 0-12.6-3.67-23.822-11.17-23.822-23.964v-44.945c0-12.935 10.782-23.98 23.822-23.98h47.627c15.864 0 29.787-13.71 29.787-29.963v-20.964h17.858c13.87 0 20.4 10.305 23.822 23.964 4.764 18.97 4.976 33.157 0 47.945-4.817 14.364-9.97 23.964-23.822 23.964H763.9v6h47.627v17.98z" fill="#ffc836"/><path d="M728.166 541.505c0-4.976 3.988-9 8.93-9 4.923 0 8.93 4.023 8.93 9 0 4.96-4.006 8.982-8.93 8.982-4.94 0-8.93-4.023-8.93-8.982zm53.59 149.798c0-4.96 4.006-8.982 8.93-8.982 4.94 0 8.93 4.023 8.93 8.982 0 4.976-3.988 9-8.93 9-4.923 0-8.93-4.023-8.93-9z" fill="#fff"/></g></svg>]=],
}
local sources = {}
local function viewer(div)
  if not div.classes:includes("codeblock") then return end
  local path, chunk = div.attributes.file, div.attributes.chunk
  assert((path ~= nil) ~= (chunk ~= nil), "Supply either file or chunk")
  local source, lang
  if chunk then
    local block = assert(sources[chunk], "Unknown codeblock source: " .. chunk)
    source, lang = block.text, block.classes[1]
  else
    local file = assert(io.open(path, "r"))
    source = file:read("*a")
    file:close()
  end
  source = source:gsub("\r\n", "\n"):gsub("\n$", "")
  local count = select(2, source:gsub("\n", "")) + 1
  local steps = {}
  for _, block in ipairs(div.content) do
    assert(block.t == "BulletList", "Use a bullet per range and note")
    for _, item in ipairs(block.content) do
      local range, note = pandoc.utils.stringify(item):match("^(%d+%-?%d*)%s+(.+)$")
      assert(range and note, "Expected a line range followed by a note")
      local first, last = range:match("^(%d+)%-(%d+)$")
      if not first then
        assert(range:match("^%d+$"), "Invalid range: " .. range)
        first, last = range, range
      end
      first, last = tonumber(first), tonumber(last)
      assert(first >= 1 and first <= last and last <= count, "Invalid range: " .. range)
      table.insert(steps, pandoc.Div({pandoc.Plain(note)}, pandoc.Attr("", {"cb-note"}, {["data-first"]=tostring(first), ["data-last"]=tostring(last)})))
    end
  end
  assert(#steps > 0, "At least one annotated range is required")
  quarto.doc.add_html_dependency({
    name = "codeblock", scripts = {"codeblock.js"}, stylesheets = {"codeblock.css"}
  })
  local attrs = div.attributes
  local suffix = path and path:lower():match("%.([%w]+)$")
  local language = attrs.language or lang or (suffix == "py" and "python" or suffix) or "r"
  local classes = {language}
  local numbered = enabled(attrs, "number_lines", true)
  if numbered then table.insert(classes, "numberLines") end
  local code = pandoc.CodeBlock(source, pandoc.Attr("", classes, {["code-line-numbers"]=tostring(numbered), ["code-copy"]="false"}))
  local panel = {}
  local frame = enabled(attrs, "codewindow", true)
  local title = attrs.code_title or chunk or path:match("[^/\\]+$")
  if frame then
    local label = {}
    if icons[language] then table.insert(label, pandoc.RawInline("html", icons[language])) end
    table.insert(label, pandoc.Str(title))
    local tab = pandoc.Div({pandoc.Plain(label)}, pandoc.Attr("", {"file"}))
    table.insert(panel, pandoc.Div({tab}, pandoc.Attr("", {"header"})))
    table.insert(panel, pandoc.Div({code}, pandoc.Attr("", {"textarea"})))
  else
    if attrs.code_title then
      table.insert(panel, pandoc.Div({pandoc.Plain(title)}, pandoc.Attr("", {"cb-title"})))
    end
    table.insert(panel, code)
  end
  local content = {pandoc.Div(panel, pandoc.Attr("", {frame and "cb-window" or "cb-plain"}))}
  for _, step in ipairs(steps) do table.insert(content, step) end
  local viewer = pandoc.Attr(div.identifier, {"cb-viewer"})
  local annotation = attrs.annotation or "tooltip"
  assert(annotation == "below" or annotation == "tooltip", "annotation must be below or tooltip")
  viewer.attributes["data-annotation"] = annotation
  local coverage = attrs.coverage or "block"
  assert(coverage == "block" or coverage == "text", "coverage must be block or text")
  viewer.attributes["data-coverage"] = coverage
  local marker = attrs.marker or "none"
  assert(marker == "highlight" or marker == "highlighter" or marker == "sketch" or marker == "none",
    "marker must be highlight, highlighter, sketch or none")
  viewer.attributes["data-marker"] = marker
  viewer.attributes["data-muted"] = tostring(enabled(attrs, "muted", true))
  viewer.attributes["data-animation"] = tostring(enabled(attrs, "animation", true))
  local styles = {}
  if attrs.muted_opacity then
    local opacity = tonumber(attrs.muted_opacity)
    assert(opacity and opacity >= 0 and opacity <= 1, "muted_opacity must be between 0 and 1")
    table.insert(styles, "--cb-muted-opacity:" .. tostring(opacity))
  end
  if attrs.marker_color then
    assert(attrs.marker_color:match("^#%x%x%x%x%x%x$"), "marker_color must be a six-digit hex color")
    table.insert(styles, "--cb-marker-color:" .. attrs.marker_color)
  end
  if attrs.code_size then
    local size = tonumber(attrs.code_size)
    assert(size and size > 0 and size < math.huge, "code_size must be positive pixels")
    table.insert(styles, string.format("--cb-code-size:%gpx", size))
  end
  if #styles > 0 then viewer.attributes.style = table.concat(styles, ";") end
  return pandoc.Div(content, viewer)
end


function Pandoc(doc)
  doc = doc:walk({CodeBlock = function(block)
    if not block.classes:includes("codeblock-source") then return end
    local id = block.identifier
    assert(id ~= "" and not sources[id], "Expected a unique codeblock-source identifier")
    block.classes = block.classes:filter(function(c) return c ~= "codeblock-source" end)
    sources[id] = block
    return {}
  end})
  return doc:walk({Div = viewer})
end
