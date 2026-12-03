-- Conserva la extensión oficial intacta y distribuye sus fuentes con el visor.
local attached = false

function Div(el)
  if attached or not el.classes:includes("cb-viewer") then return end
  for _, file in ipairs({"plex-mono-400.ttf", "ibm-plex-sans-light.woff2", "OFL-Mono.txt", "OFL.txt"}) do
    quarto.doc.attach_to_dependency("codeblock", {
      path = "../_extensions/codeblock/fonts/" .. file,
      name = "fonts/" .. file
    })
  end
  attached = true
end
