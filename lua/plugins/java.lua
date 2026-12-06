return {
  "nvim-java/nvim-java",
  ft = { "java" },
  dependencies = {
    "JavaHello/spring-boot.nvim",
    "MunifTanjim/nui.nvim",
    "mfussenegger/nvim-dap",
  },
  config = function()
    require("java").setup({
      -- JDTLS runs on Java 25; project runtimes are configured below.
      jdk = {
        auto_install = true,
        version = "25",
      },
    })

    -- Add any installed project JDKs by defining JAVA_HOME_<version>.
    -- Example: JAVA_HOME_8, JAVA_HOME_17, JAVA_HOME_27.
    -- Adding Java 28 later only requires JAVA_HOME_28; no Lua change is needed.
    local runtimes = {}
    for version = 8, 28 do
      local path = vim.env["JAVA_HOME_" .. version]
      if path and path ~= vim.NIL and path ~= "" then
        table.insert(runtimes, {
          name = "JavaSE-" .. version,
          path = path,
          default = version == 25,
        })
      end
    end

    if #runtimes > 0 then
      vim.lsp.config("jdtls", {
        settings = {
          java = {
            configuration = {
              runtimes = runtimes,
            },
          },
        },
      })
    end

    vim.lsp.enable("jdtls")
  end,
}
