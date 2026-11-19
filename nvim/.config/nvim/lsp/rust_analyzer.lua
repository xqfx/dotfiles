return {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  root_markers = { 'Cargo.toml', 'rust-project.json' },
  settings = {
    ['rust-analyzer'] = {
      -- 不跑 cargo check（完整检查交给 :make）；但宏必须展开，否则 clap derive 全是误报
      checkOnSave = false,
      procMacro = { enable = true },

      -- RA 自己的诊断是增量分析，几乎零开销，留着才能看到类型/语法错误
      diagnostics = { enable = true },

      -- 补全里显示完整签名，零成本
      completion = { fullFunctionSignatures = { enable = true } },

      inlayHints = {
        typeHints = { enable = true, hideInferredTypes = false },  -- let x → let x: i32
        bindingModeHints = { enable = true },
        parameterHints   = { enable = false },
        chainingHints    = { enable = false },
      },
    },
  },
}
