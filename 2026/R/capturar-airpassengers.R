# Desde la raíz del repositorio: Rscript 2026/R/capturar-airpassengers.R
# Requiere Chrome o Chromium y los paquetes de la app, chromote y processx.
capturar <- function() {
  argumentos <- commandArgs(trailingOnly = FALSE)
  script <- sub("^--file=", "", grep("^--file=", argumentos, value = TRUE))
  curso <- dirname(dirname(normalizePath(script, mustWork = TRUE)))
  app <- file.path(curso, "apps", "airpassengers-01-start")
  destino <- file.path(curso, "assets", "airpassengers")
  dir.create(destino, recursive = TRUE, showWarnings = FALSE)

  puerto <- httpuv::randomPort()
  url <- sprintf("http://127.0.0.1:%d", puerto)
  registro <- tempfile("airpassengers-", fileext = ".log")
  on.exit(unlink(registro), add = TRUE)
  proceso <- processx::process$new(
    file.path(R.home("bin"), "Rscript"),
    c("--vanilla", "-e", sprintf(
      "shiny::runApp('.', port = %d, host = '127.0.0.1', launch.browser = FALSE)", puerto
    )),
    wd = app, stdout = registro, stderr = "2>&1", cleanup_tree = TRUE
  )
  on.exit(proceso$kill_tree(), add = TRUE, after = FALSE)

  esperar <- function(condicion, mensaje) {
    limite <- Sys.time() + 30
    repeat {
      if (isTRUE(condicion())) return(invisible(NULL))
      if (!proceso$is_alive() || Sys.time() > limite) {
        log <- if (file.exists(registro)) readLines(registro, warn = FALSE) else character()
        stop(paste(c(mensaje, log), collapse = "\n"), call. = FALSE)
      }
      Sys.sleep(0.2)
    }
  }
  esperar(function() {
    tryCatch(curl::curl_fetch_memory(url)$status_code == 200L, error = function(e) FALSE)
  }, "La primera app no abrió.")

  navegador <- chromote::ChromoteSession$new(width = 1240, height = 700)
  on.exit(navegador$close(), add = TRUE, after = FALSE)
  navegador$Page$navigate(url)
  evaluar <- function(js) {
    salida <- navegador$Runtime$evaluate(js, returnByValue = TRUE)
    if (!is.null(salida$exceptionDetails)) {
      stop(salida$result$description, call. = FALSE)
    }
    salida$result$value
  }
  esperar(function() evaluar("
    Boolean(document.querySelector('#serie img')?.naturalWidth &&
            document.querySelector('#horizonte')?.closest('.form-group')?.querySelector('.irs'))
  "), "El gráfico o el deslizador no terminaron de cargar.")

  evaluar("
    const estilo = document.createElement('style');
    estilo.textContent = `
      .captura-amarilla {
        position: fixed;
        z-index: 1000;
        box-sizing: border-box;
        pointer-events: none;
        border: 4px solid #e6ad16;
        border-radius: 8px;
      }
    `;
    document.head.append(estilo);
    true;
  ")
  navegador$screenshot(file.path(destino, "vista-general.png"))
  vistas <- list(
    pagina = "document.querySelector('aside.sidebar').closest('.bslib-sidebar-layout')",
    sidebar = "document.querySelector('aside.sidebar')",
    horizonte = "document.querySelector('#horizonte').closest('.form-group')",
    color = "document.querySelector('#color').closest('.form-group')",
    tarjeta = "document.querySelector('#serie').closest('.card')",
    encabezado = "document.querySelector('#serie').closest('.card').querySelector('.card-header')",
    serie = "document.querySelector('#serie')"
  )
  capturar_vista <- function(nombre, archivo = nombre) {
    margen <- if (nombre %in% c("horizonte", "color")) 6L else 0L
    evaluar(sprintf("
      (() => {
        document.querySelector('.captura-amarilla')?.remove();
        const caja = (%s)?.getBoundingClientRect();
        if (!caja?.width) {
          throw new Error('No se encontró el elemento visible para %s');
        }
        const margen = %d;
        const contorno = document.createElement('div');
        contorno.className = 'captura-amarilla';
        Object.assign(contorno.style, {
          left: (caja.left - margen) + 'px',
          top: (caja.top - margen) + 'px',
          width: (caja.width + 2 * margen) + 'px',
          height: (caja.height + 2 * margen) + 'px'
        });
        document.body.append(contorno);
      })();
    ", vistas[[nombre]], nombre, margen))
    navegador$screenshot(file.path(destino, paste0(archivo, ".png")))
  }
  for (nombre in names(vistas)) {
    capturar_vista(nombre)
  }

  evaluar("
    (() => {
      const input = document.querySelector('#horizonte');
      window.serieOriginal = document.querySelector('#serie img').src;
      window.jQuery(input).data('ionRangeSlider').update({from: 24});
      Shiny.setInputValue('horizonte', 24, {priority: 'event'});
    })();
  ")
  esperar(function() evaluar("
    (() => {
      const imagen = document.querySelector('#serie img');
      return Boolean(imagen?.complete && imagen.naturalWidth &&
                     imagen.src !== window.serieOriginal &&
                     document.querySelector('#horizonte').value === '24');
    })();
  "), "La app no actualizó el pronóstico a 24 meses.")
  capturar_vista("horizonte", "horizonte-24")
  capturar_vista("serie", "serie-24")
}

capturar()
