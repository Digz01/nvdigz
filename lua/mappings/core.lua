local map = vim.keymap.set

-- edição
map("i", "jk", "<ESC>", { desc = "Sair do modo insert" })

map({ "n", "v" }, "<C-q>", "<cmd>q!<CR>", { desc = "Fechar janela sem salvar" })
map("v", "<", "<gv", { desc = "Indentar e manter seleção" })
map("v", ">", ">gv", { desc = "Desindentar e manter seleção" })

-- arquivos
map("n", "<C-n>", "<cmd>Neotree toggle<CR>", { desc = "Alternar Neo-tree" })
map("n", "<leader>e", "<cmd>Neotree focus<CR>", { desc = "Focar no Neo-tree" })

-- janelas
map("n", "<C-Up>", "<cmd>resize -2<CR>", { desc = "Diminuir altura" })
map("n", "<C-Down>", "<cmd>resize +2<CR>", { desc = "Aumentar altura" })
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Diminuir largura" })
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Aumentar largura" })

-- LSP
map("n", "<leader>f", vim.diagnostic.open_float, { desc = "LSP: ver diagnóstico" })

-- C/C++/C#: ponto e vírgula no fim da linha
map("i", "<A-;>", "<C-o>A;", { desc = "Adicionar ; no fim" })
map("n", "<leader>;", "m`A;<Esc>``", { desc = "Adicionar ; no fim" })

-- Execução rápida de arquivo único (fora de projetos PlatformIO)
local function run_code(term_mode)
  vim.cmd "write"

  local ft = vim.bo.filetype
  local file = vim.fn.shellescape(vim.fn.expand "%:p")
  local out = vim.fn.shellescape(vim.fn.expand "%:p:r")
  local cmd

  if ft == "c" then
    cmd = ("gcc -g -Wall -Wextra %s -o %s && %s"):format(file, out, out)
  elseif ft == "cpp" then
    cmd = ("g++ -g -Wall -Wextra %s -o %s && %s"):format(file, out, out)
  elseif ft == "cs" then
    cmd = "dotnet run"
  else
    vim.notify("Sem runner rápido para o filetype: " .. ft, vim.log.levels.WARN, { title = "Runner" })
    return
  end

  require("nvchad.term").runner {
    pos = term_mode,
    cmd = cmd,
    id = "run_" .. term_mode,
    clear_cmd = "",
  }
end

map("n", "<F10>", function()
  run_code "vsp"
end, { desc = "Rodar arquivo (vertical)" })

map("n", "<F11>", function()
  run_code "float"
end, { desc = "Rodar arquivo (flutuante)" })

map("n", "<F12>", function()
  run_code "sp"
end, { desc = "Rodar arquivo (horizontal)" })
