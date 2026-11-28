-- C++ setup: clangd, formatter, compile/run keys, snippets
local run = function(extra)
  return function()
    vim.cmd("write")
    local f = vim.fn.expand("%:p")
    local out = vim.fn.expand("%:p:r")
    local cmd = string.format(
      "g++ -std=c++20 -Wall -Wextra -g %s '%s' -o '%s' && '%s'",
      extra, f, out, out
    )
    vim.cmd("botright 15split | terminal " .. cmd)
    vim.cmd("startinsert")
  end
end

return {
  -- clangd + treesitter + debugger (installed through mason)
  { import = "lazyvim.plugins.extras.lang.clangd" },

  -- punctuation: auto close brackets/quotes
  { "nvim-mini/mini.pairs", opts = {} },

  {
    "L3MON4D3/LuaSnip",
    config = function()
      local ls = require("luasnip")
      local s, t, i = ls.snippet, ls.text_node, ls.insert_node
      ls.add_snippets("cpp", {
        s("cp", {
          t({
            "#include <bits/stdc++.h>",
            "using namespace std;",
            "",
            "int main() {",
            "    ios::sync_with_stdio(false);",
            "    cin.tie(nullptr);",
            "    ",
          }),
          i(0),
          t({ "", "    return 0;", "}" }),
        }),
        s("lc", {
          t({ "class Solution {", "public:", "    " }),
          i(1, "int"),
          t(" "),
          i(2, "solve"),
          t("("),
          i(3),
          t({ ") {", "        " }),
          i(0),
          t({ "", "    }", "};" }),
        }),
        s("fori", {
          t("for (int "), i(1, "i"), t(" = 0; "), i(2, "i"), t(" < "), i(3, "n"),
          t("; ++"), i(4, "i"), t({ ") {", "    " }), i(0), t({ "", "}" }),
        }),
        s("inc", { t("#include <"), i(1, "vector"), t(">") }),
      })
    end,
  },

  {
    "LazyVim/LazyVim",
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "cpp", "c" },
        callback = function(ev)
          local m = function(k, fn, d)
            vim.keymap.set("n", k, fn, { buffer = ev.buf, desc = d })
          end
          m("<leader>rr", run(""), "Compile + run")
          m("<leader>rs", run("-fsanitize=address,undefined"), "Run with sanitizers")
          -- quick include under cursor line 1
          m("<leader>ri", function()
            local h = vim.fn.input("include <")
            if h ~= "" then
              vim.api.nvim_buf_set_lines(0, 0, 0, false, { "#include <" .. h .. ">" })
            end
          end, "Add #include")
        end,
      })
    end,
  },
}
