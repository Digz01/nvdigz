local map = vim.keymap.set

-- Controle do depurador
map("n", "<F4>", function()
  require("dap").continue()
end, { desc = "DAP: iniciar/continuar" })

map("n", "<F5>", function()
  require("dap").step_over()
end, { desc = "DAP: step over" })

map("n", "<F6>", function()
  require("dap").step_into()
end, { desc = "DAP: step into" })

map("n", "<F7>", function()
  require("dap").step_out()
end, { desc = "DAP: step out" })

map("n", "<leader>db", function()
  require("dap").toggle_breakpoint()
end, { desc = "DAP: breakpoint" })

map("n", "<leader>dt", function()
  require("dap").terminate()
end, { desc = "DAP: terminar sessão" })

map("n", "<leader>du", function()
  require("dapui").toggle()
end, { desc = "DAP: alternar interface" })

-- Python (nvim-dap-python)
map("n", "<leader>dpt", function()
  require("dap-python").test_method()
end, { desc = "DAP: testar método Python" })

map("n", "<leader>dpc", function()
  require("dap-python").test_class()
end, { desc = "DAP: testar classe Python" })

map("n", "<leader>dpf", function()
  require("dap-python").test_file()
end, { desc = "DAP: testar arquivo Python" })
