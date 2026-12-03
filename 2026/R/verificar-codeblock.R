# Desde 2026: Rscript R/verificar-codeblock.R [http://127.0.0.1:8765/]
# Requiere chromote y jsonlite; no modifica las presentaciones.
library(chromote)
library(jsonlite)
argumentos <- commandArgs(trailingOnly = TRUE)
base <- if (length(argumentos)) argumentos[1] else "http://127.0.0.1:8765/"
dir.create(".interno", showWarnings = FALSE)
registro <- list()

for (ancho in c(1600, 1280)) for (numero in 1:2) {
  b <- ChromoteSession$new(width = ancho, height = ancho * 9 / 16)
  evaluar <- function(js) {
    respuesta <- b$Runtime$evaluate(js, returnByValue = TRUE, awaitPromise = TRUE)
    if (!is.null(respuesta$exceptionDetails)) stop(respuesta$result$description)
    respuesta$result$value
  }
  b$Emulation$setEmulatedMedia(features = list(list(name = "prefers-reduced-motion", value = "no-preference")))
  b$Page$navigate(paste0(base, sprintf("slides-%02d.html", numero)))
  Sys.sleep(2)
  evaluar("new Promise((resolve,reject)=>{const start=Date.now();const t=setInterval(()=>{if(window.Reveal?.isReady()&&document.querySelector('.cb-anchor')){clearInterval(t);resolve(true)}else if(Date.now()-start>30000){clearInterval(t);reject(Error('Codeblock no esta listo'))}},50)})")
  estado <- evaluar("({viewers:document.querySelectorAll('.cb-viewer').length,legacy:[...document.scripts].some(s=>/codefrag|code-highlights|code-tooltips/.test(s.src)),ids:[...document.querySelectorAll('section[data-input-id],section[data-output-id]')].every(s=>s.querySelector('.id-compartido')),urls:[...document.querySelectorAll('script[src],link[href]')].map(e=>e.src||e.href).filter(u=>/codeblock[.](js|css)/.test(u))})")
  stopifnot(estado$viewers == if (numero == 1) 4 else 3, !estado$legacy,
            estado$ids, all(grepl("[?]v=[a-f0-9]{32}$", unlist(estado$urls))))
  visores <- evaluar("[...document.querySelectorAll('.cb-viewer')].map(r=>({slide:r.closest('section').id,notes:r.querySelectorAll('.cb-note').length}))")
  for (visor in visores) {
    selector <- paste0("#", visor$slide)
    evaluar(paste0("(()=>{window.__section=document.querySelector(", toJSON(selector, auto_unbox=TRUE), ");window.__root=__section.querySelector('.cb-viewer');for(const type of ['animationstart','animationend'])__root.addEventListener(type,e=>window.__animations?.push({type:e.type,name:e.animationName,elapsed:e.elapsedTime}));const i=Reveal.getIndices(__section);Reveal.slide(i.h,i.v,-1);return true})()"))
    Sys.sleep(.6)
    for (direccion in c("adelante", "atras")) for (paso in seq_len(visor$notes)) {
      esperado <- if (direccion == "adelante") paso - 1L else visor$notes - paso - 1L
      evaluar("window.__samples=[];window.__animations=[];window.__start=performance.now();window.__sample=()=>{const n=__root.querySelector('.cb-note:not([hidden])');__samples.push({ms:performance.now()-__start,top:__root.querySelector('pre').scrollTop,opacity:n?Number(getComputedStyle(n).opacity):null});if(performance.now()-__start<380)requestAnimationFrame(__sample)};requestAnimationFrame(__sample);true")
      tecla <- if (direccion == "adelante") "PageDown" else "PageUp"
      codigo <- if (direccion == "adelante") 34L else 33L
      b$Input$dispatchKeyEvent(type="keyDown", key=tecla, code=tecla, windowsVirtualKeyCode=codigo)
      b$Input$dispatchKeyEvent(type="keyUp", key=tecla, code=tecla, windowsVirtualKeyCode=codigo)
      Sys.sleep(.4)
      resultado <- evaluar("(()=>{const n=__root.querySelector('.cb-note:not([hidden])');const lines=[...__root.querySelectorAll('.cb-line')];const selected=lines.filter(l=>l.classList.contains('cb-mark'));return {slide:Reveal.getCurrentSlide().id,step:Reveal.getIndices().f??-1,first:n?Number(n.dataset.first):null,last:n?Number(n.dataset.last):null,selected:selected.length,samples:__samples,events:__animations,fade:__samples.some(s=>s.opacity>0&&s.opacity<1)||__animations.some(e=>e.type==='animationstart'&&e.name==='cb-tooltip-in'),scroll:[...new Set(__samples.map(s=>s.top))].length}})()")
      registro[[length(registro)+1L]] <- c(list(width=ancho, deck=numero, direction=direccion), resultado)
      write_json(registro, ".interno/codeblock-mantencion.json", auto_unbox=TRUE, pretty=TRUE)
      stopifnot(resultado$slide == visor$slide, resultado$step == esperado)
      if (esperado >= 0) {
        stopifnot(resultado$selected == resultado$last - resultado$first + 1L)
        if (!resultado$fade) stop(sprintf("Sin animacion: %s, %d px, %s, paso %d", visor$slide, ancho, direccion, paso))
      } else stopifnot(resultado$selected == 0)
      if (ancho == 1600 && direccion == "adelante" && paso == 5 && visor$slide == "app-01-repaso") {
        writeBin(base64_dec(b$Page$captureScreenshot()$data), ".interno/codeblock-mantencion.png")
      }
    }
    write_json(registro, ".interno/codeblock-mantencion.json", auto_unbox=TRUE, pretty=TRUE)
    cat(sprintf("%d px: %s, %d avances y retrocesos correctos.\n", ancho, visor$slide, visor$notes))
  }
  b$Emulation$setEmulatedMedia(features = list(list(name="prefers-reduced-motion",value="reduce")))
  evaluar("(()=>{const i=Reveal.getIndices(__section);Reveal.slide(i.h,i.v,-1);Reveal.next();return true})()")
  reducido <- evaluar("(()=>{const n=__root.querySelector('.cb-note:not([hidden])');const s=getComputedStyle(n);return {opacity:s.opacity,animation:s.animationName}})()")
  stopifnot(reducido$opacity == "1", reducido$animation == "none")
  b$close()
}
cat("Codeblock: siete visores verificados en ambos sentidos y tamaños; movimiento reducido correcto.\n")
