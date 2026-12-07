local map = vim.keymap.set

-- Grupo completo (which-key): <leader>P
-- Binds diretos para o dia a dia:
map("n", "<leader>pi", "<cmd>Pioinit<CR>", { desc = "PlatformIO: iniciar projeto" })
map("n", "<leader>pb", "<cmd>Piocmdf run<CR>", { desc = "PlatformIO: build" })
map("n", "<leader>pu", "<cmd>Piocmdf run -t upload<CR>", { desc = "PlatformIO: upload" })
map("n", "<leader>pm", "<cmd>Piocmdh run -t monitor<CR>", { desc = "PlatformIO: monitor serial" })
map("n", "<leader>pc", "<cmd>Piocmdf run -t clean<CR>", { desc = "PlatformIO: clean" })
map("n", "<leader>pf", "<cmd>Piocmdf run -t fullclean<CR>", { desc = "PlatformIO: full clean" })
map("n", "<leader>pd", "<cmd>Piocmdf device list<CR>", { desc = "PlatformIO: listar dispositivos" })
map("n", "<leader>ps", "<cmd>Piocmdf run -t size<CR>", { desc = "PlatformIO: tamanho do firmware" })
map("n", "<leader>pL", "<cmd>PioLSP<CR>", { desc = "PlatformIO: gerar compile_commands.json" })
map("n", "<leader>pC", "<cmd>Piocmdf run -t compiledb<CR>", { desc = "PlatformIO: compilation database" })
map("n", "<leader>pX", "<cmd>Piocmdf test<CR>", { desc = "PlatformIO: rodar testes" })
map("n", "<leader>pD", "<cmd>Piodebug<CR>", { desc = "PlatformIO: debug (pio)" })
map("n", "<leader>pT", "<cmd>PioTermList<CR>", { desc = "PlatformIO: listar terminais" })
