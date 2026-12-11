local M = {}

function M.setup()
  local capabilities = require("blink.cmp").get_lsp_capabilities()

  vim.lsp.config("*", {
    capabilities = capabilities,
    root_markers = { ".git" },
  })

  vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    severity_sort = true,
    update_in_insert = false,
    float = {
      border = "rounded",
      source = "if_many",
    },
  })

  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(event)
      local opts = { buffer = event.buf, silent = true }
      vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
      vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
      vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
      vim.keymap.set("n", "<leader>la", vim.lsp.buf.code_action, { buffer = event.buf, desc = "LSP code action" })
      vim.keymap.set("n", "<leader>lr", vim.lsp.buf.rename, { buffer = event.buf, desc = "LSP rename" })
    end,
  })

  -- Neovim's native LSP setup does not provide :LspRestart (nvim-lspconfig does).
  vim.api.nvim_create_user_command("LspRestart", function()
    local bufnr = vim.api.nvim_get_current_buf()
    local clients = vim.lsp.get_clients({ bufnr = bufnr })
    local configs = {}

    for _, client in ipairs(clients) do
      table.insert(configs, vim.deepcopy(client.config))
      client:stop(true)
    end

    vim.defer_fn(function()
      for _, config in ipairs(configs) do
        vim.lsp.start(config, { bufnr = bufnr })
      end
    end, 100)
  end, { desc = "Restart LSP clients for the current buffer" })

  vim.lsp.enable({ "clangd", "lua_ls", "rust_analyzer", "typescript", "tailwindcss" })
end

return M
