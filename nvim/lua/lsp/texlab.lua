-- ============================================================
-- LALEX · Configuración de TexLab para vim.lsp.config
-- La compilación y el visor los gestiona VimTeX (latexmk + SumatraPDF);
-- TexLab solo aporta completado, símbolos, referencias y diagnósticos.
-- ============================================================

return {
  cmd = { 'texlab' },
  filetypes = { 'tex', 'plaintex', 'bib', 'sty', 'latex', 'cls' },
}
