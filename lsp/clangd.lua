return {
  cmd = { "clangd", "--background-index", "--clang-tidy" },
  root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".jj", ".git" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
}
