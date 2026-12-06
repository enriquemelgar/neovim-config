return {
  "nvimtools/none-ls.nvim",
  dependencies = {
    "nvimtools/none-ls-extras.nvim",
  },
  config = function()
    local null_ls = require("null-ls")
    null_ls.setup({
      sources = {
        null_ls.builtins.formatting.stylua.with({
          -- Pass CLI arguments to force 2 spaces instead of the default 4 or tabs
          extra_args = { "--indent-type", "Spaces", "--indent-width", "2" },
        }),
        null_ls.builtins.formatting.clang_format.with({
          filetypes = { "c", "cpp", "objc", "objcpp" },
        }),
        -- null_ls.builtins.formatting.spell,

        -- Typescript/Javascript --
         -- require("none-ls.diagnostics.eslint"),
        require("none-ls.diagnostics.eslint_d"),
        null_ls.builtins.formatting.prettierd.with({
          filetypes = {
            "typescript",
            "typescriptreact",
            "javascript",
            "javascriptreact",
            "css",
            "html",
            "json",
          },
        }),
      },
    })
    vim.keymap.set("n", "<leader>gf", function()
      local clients = vim.lsp.get_clients({ bufnr = 0 })
      local has_null_ls = vim.iter(clients):any(function(client)
        return client.name == "null-ls" or client.name == "none-ls"
      end)

      vim.lsp.buf.format({
        async = true,
        filter = function(client)
          if has_null_ls then
            return client.name == "null-ls" or client.name == "none-ls"
          end
          return client:supports_method("textDocument/formatting")
        end,
      })
    end, { desc = "Format buffer" })
    vim.keymap.set("n", "<leader>gd", vim.lsp.buf.type_definition, { desc = "Go to type definition" })
    vim.keymap.set("n", "<leader>ge", vim.diagnostic.open_float, { desc = "Open diagnostic float" })
  end,
}
