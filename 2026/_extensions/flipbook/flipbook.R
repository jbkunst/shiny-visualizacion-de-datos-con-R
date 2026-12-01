# Prepare a Reveal.js flipbook from a trusted local R script.
flipbook <- function(path, code_title = basename(path), output_title = "Console",
                     codewindow = TRUE, ratio = c(50, 50), steps = NULL, code_size = NULL,
                     number_lines = FALSE, fig_size = c(8, 16 / 3)) {
  if (!is.numeric(fig_size) || length(fig_size) != 2L || any(!is.finite(fig_size) | fig_size <= 0))
    stop("fig_size must contain a positive width and height in inches.")
  if (!file.exists(path) && requireNamespace("knitr", quietly = TRUE)) {
    path <- file.path(dirname(knitr::current_input(dir = TRUE)), path)
  }
  if (!is.null(code_size) && !(is.numeric(code_size) && length(code_size) == 1L &&
                               is.finite(code_size) && code_size > 0))
    stop("code_size must be a positive, finite size in pixels.")
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  source <- paste(lines, collapse = "\n")
  exprs <- parse(text = lines, keep.source = TRUE)
  tree <- utils::getParseData(exprs)
  if (!length(exprs)) stop("The script contains no expressions.")
  if (!is.numeric(ratio) || length(ratio) != 2L || any(!is.finite(ratio) | ratio <= 0))
    stop("ratio must contain two positive finite numbers.")

  # R's parser expands tab stops in source coordinates. Map them back to characters.
  offset <- c(0L, cumsum(nchar(lines) + 1L))
  position <- function(line, col) {
    chars <- strsplit(lines[line], "", fixed = TRUE)[[1L]]
    if ("\t" %in% chars) {
      widths <- Reduce(function(n, ch) if (ch == "\t") n + 8L - n %% 8L else n + 1L,
                       chars, init = 0L, accumulate = TRUE)[-1L]
      col <- sum(widths <= col)
    }
    offset[line] + col
  }
  children <- function(id) tree[tree$parent == id & tree$token != "COMMENT", , drop = FALSE]
  # Follow only the outer pipeline or a ggplot layer chain.
  stages <- function(node) {
    parts <- children(node$id)
    has_op <- nrow(parts) == 3L && (parts$token[2] == "PIPE" ||
      (parts$text[2] == "+" && grepl("^(ggplot2::)?ggplot\\s*\\(",
        utils::getParseText(tree, node$id), perl = TRUE)))
    if (!has_op) return(list(node))
    c(stages(parts[1L, ]), list(node))
  }

  env <- new.env(parent = parent.frame())
  # Preserve one computed value per stage, including random or stateful calls.
  dependencies <- list()
  evaluate_stage <- function(text) {
    image <- tempfile(fileext = ".png")
    on.exit(unlink(image), add = TRUE)
    grDevices::png(image, width = fig_size[1], height = fig_size[2], units = "in", res = 120)
    device <- grDevices::dev.cur()
    on.exit(if (device %in% grDevices::dev.list()) grDevices::dev.off(device), add = TRUE)
    grDevices::dev.control(displaylist = "enable")
    printed <- capture.output({
      result <- withVisible(eval(parse(text = text), env))
      if (result$visible && !inherits(result$value, "htmlwidget")) print(result$value)
    })
    # A new device has no recorded drawing calls, even if a package initializes grid.
    has_plot <- !is.null(grDevices::recordPlot()[[1L]])
    grDevices::dev.off(device)
    env$.flipbook_value <- result$value
    if (result$visible && inherits(result$value, "htmlwidget")) {
      rendered <- htmltools::renderTags(htmltools::as.tags(result$value))
      dependencies <<- c(dependencies, rendered$dependencies)
      return(as.character(rendered$html))
    }
    if (has_plot && file.exists(image) && file.size(image) > 0)
      return(as.character(htmltools::tags$img(alt = "R plot", src = base64enc::dataURI(file = image, mime = "image/png"))))
    if (length(printed)) return(as.character(htmltools::tags$pre(paste(printed, collapse = "\n"))))
    NULL
  }

  roots <- tree[tree$parent == 0L & tree$token == "expr", ]
  outputs <- events <- list()
  cursor <- 0L
  latest <- NULL
  for (i in seq_len(nrow(roots))) {
    root <- roots[i, ]
    segments <- stages(root)
    assigned <- FALSE
    assignment <- children(root$id)
    if (nrow(assignment) == 3L && assignment$text[2L] %in% c("<-", "=")) {
      rhs <- stages(assignment[3L, ])
      if (length(rhs) > 1L) {
        assigned <- TRUE
        segments <- rhs
      }
    }
    for (j in seq_along(segments)) {
      node <- segments[[j]]
      stop_at <- position(node$line2, node$col2)
      segment <- substr(source, cursor + 1L, stop_at)
      task <- if (j == 1L) utils::getParseText(tree, node$id) else {
        parts <- children(node$id)
        start <- position(parts$line1[2], parts$col1[2] - 1L) + 1L
        paste(".flipbook_value", substr(source, start, stop_at))
      }
      output <- evaluate_stage(task)
      if (assigned && j == length(segments)) {
        target <- parse(text = utils::getParseText(tree, assignment$id[1L]))[[1L]]
        eval(call("<-", target, quote(.flipbook_value)), env)
      }
      if (!is.null(output)) {
        latest <- length(outputs)
        outputs[[latest + 1L]] <- output
      }
      events[[length(events) + 1L]] <- list(code = segment, output = latest)
      cursor <- stop_at
    }
  }
  last <- length(events)
  events[[last]]$code <- paste0(events[[last]]$code, substring(source, cursor + 1L))
  if (!is.null(steps)) {
    if (!is.list(steps) || any(lengths(steps) == 0L) ||
        !identical(as.numeric(unlist(steps)), as.numeric(seq_along(events))))
      stop("steps must group every stage once, in source order (starting at 1).")
    events <- lapply(steps, function(idx) list(
      code = paste0(vapply(events[idx], "[[", "", "code"), collapse = ""),
      output = events[[tail(idx, 1L)]]$output))
  }
  book <- list(language = "r", code_title = code_title, output_title = output_title,
               codewindow = codewindow, ratio = ratio, steps = events, outputs = outputs)
  payload <- jsonlite::toJSON(book, auto_unbox = TRUE, null = "null")
  style <- if (!is.null(code_size)) sprintf("--flipbook-code-size:%gpx", code_size)
  container <- htmltools::tags$div(class = "flipbook", style = style, `data-book` = as.character(payload))
  markup <- as.character(container)
  if (isTRUE(number_lines)) {
    # Let the document's Pandoc theme highlight each cumulative source block.
    pieces <- vapply(events, "[[", character(1), "code")
    prefixes <- Reduce(paste0, pieces, accumulate = TRUE)
    fence <- paste(rep("`", max(3L, max(attr(gregexpr("`+", source)[[1]], "match.length")) + 1L)), collapse = "")
    blocks <- paste0(fence, '{.r .numberLines code-copy="false"}\n', prefixes, "\n", fence)
    markup <- paste(markup, "::: {.fb-source-steps}", paste(blocks, collapse = "\n\n"), ":::", sep = "\n\n")
  }
  knitr::asis_output(markup, meta = htmltools::resolveDependencies(dependencies))
}
