-- ruff is here for lint diagnostics and code actions. Formatting goes through
-- conform (ruff_format), so drop the LSP formatting capability to keep
-- `lsp_format = "fallback"` from ever picking it up.
return {
  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
    -- basedpyright provides hover for Python.
    client.server_capabilities.hoverProvider = false
  end,
}
