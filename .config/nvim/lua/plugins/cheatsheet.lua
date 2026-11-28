-- <leader>k : floating cheat sheet of my keys
local lines = {
  "  MY KEYS  (q or Esc to close)",
  "",
  "  C++",
  "  <leader>rr   compile + run",
  "  <leader>rs   run with sanitizers",
  "  <leader>ri   add #include",
  "",
  "  SNIPPETS (type, then Tab)",
  "  cp     contest template",
  "  lc     leetcode Solution class",
  "  fori   for loop",
  "  inc    #include <>",
  "",
  "  LEETCODE",
  "  <leader>Lo   menu",
  "  <leader>Ld   daily problem",
  "  <leader>Ll   problem list",
  "  <leader>Lr   run tests",
  "  <leader>Ls   submit",
  "",
  "  CODE",
  "  gd   go to definition",
  "  K    docs under cursor",
  "  <leader>ca   code action (fix/add include)",
  "  <leader>cf   format",
  "  <leader>cr   rename",
  "",
  "  GENERAL",
  "  <leader><space>   find file",
  "  <leader>/         search text",
  "  <leader>e         file tree",
  "  <leader>      (wait) shows all keys",
}

local function show()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  local w, h = 50, #lines
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = w,
    height = h,
    col = math.floor((vim.o.columns - w) / 2),
    row = math.floor((vim.o.lines - h) / 2),
    style = "minimal",
    border = "rounded",
  })
  for _, k in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", k, "<cmd>close<cr>", { buffer = buf })
  end
end

return {
  "folke/which-key.nvim",
  keys = { { "<leader>k", show, desc = "Cheat sheet" } },
}
