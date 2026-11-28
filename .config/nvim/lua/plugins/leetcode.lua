return {
  "kawre/leetcode.nvim",
  build = ":TSUpdate html",
  cmd = "Leet",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-telescope/telescope.nvim",
  },
  opts = { lang = "cpp" },
  keys = {
    { "<leader>Lo", "<cmd>Leet<cr>", desc = "Leetcode menu" },
    { "<leader>Lr", "<cmd>Leet run<cr>", desc = "Leetcode run" },
    { "<leader>Ls", "<cmd>Leet submit<cr>", desc = "Leetcode submit" },
    { "<leader>Ld", "<cmd>Leet daily<cr>", desc = "Leetcode daily" },
    { "<leader>Ll", "<cmd>Leet list<cr>", desc = "Leetcode list" },
  },
}
