-- Debugging: nvim-dap + dap-ui. Adapters/configurations: lua/custom/dap.lua
-- (codelldb for C/C++, installed by Mason).
local function dap() return require "dap" end
local function dapui() return require "dapui" end

return {
  "rcarriga/nvim-dap-ui",
  dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
  config = function()
    require "custom.dap"
  end,
  keys = {
    { "<leader>dc", function() dap().continue() end, desc = "Dap | Continue" },
    { "<leader>do", function() dap().step_over() end, desc = "Dap | Step Over" },
    { "<leader>di", function() dap().step_into() end, desc = "Dap | Step Into" },
    { "<leader>dO", function() dap().step_out() end, desc = "Dap | Step Out" },
    { "<leader>db", function() dap().toggle_breakpoint() end, desc = "Dap | Toggle Breakpoint" },
    { "<leader>dB", function() dap().set_breakpoint(vim.fn.input "Condition: ") end, desc = "Dap | Conditional Breakpoint" },
    { "<leader>du", function() dapui().toggle() end, desc = "Dap | Toggle UI" },
    { "<leader>de", function() dapui().eval() end, desc = "Dap | Evaluate Expression" },
    { "<leader>dr", function() dap().repl.open() end, desc = "Dap | Open REPL" },
    {
      "<leader>dt",
      function()
        dap().terminate()
        dapui().close()
      end,
      desc = "Dap | Terminate",
    },
    { "<leader>dl", function() dap().run_last() end, desc = "Dap | Run Last" },
    { "<leader>dh", function() require("dap.ui.widgets").hover() end, mode = { "n", "v" }, desc = "Dap | Hover Variables" },
  },
}
