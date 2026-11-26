code_block <- function(path, descriptions = NULL, single_copy = TRUE) {
  path <- file.path(dirname(knitr::current_input(dir = TRUE)), path)
  code <- readLines(path, encoding = "UTF-8", warn = FALSE)

  if (is.null(descriptions)) {
    return(cat("```{.r .workshop-code}", paste(code, collapse = "\n"), "```", sep = "\n"))
  }

  ranges <- names(descriptions)
  first_lines <- as.integer(sub("-.*", "", ranges))
  code[first_lines] <- paste(code[first_lines], sprintf("# <%d>", seq_along(descriptions)))
  attribute <- if (single_copy) "data-workshop-highlights" else "code-line-numbers"
  steps <- paste(ranges, collapse = "|")
  if (!single_copy) steps <- paste0("|", steps)
  fence <- sprintf('```{.r .workshop-code %s="%s"}', attribute, steps)
  notes <- sprintf("%d. **%d.** %s", seq_along(descriptions), seq_along(descriptions), descriptions)
  cat(fence, paste(code, collapse = "\n"), "```", "", notes, sep = "\n")
}