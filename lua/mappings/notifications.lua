local map = vim.keymap.set

map("n", "<leader>sn", "<cmd>NvNotifyHistory<CR>", { desc = "Notificações: histórico" })
map("n", "<leader>sd", "<cmd>NvNotifyDnd<CR>", { desc = "Notificações: alternar DND" })
map("n", "<leader>sl", "<cmd>NvNotifyLog<CR>", { desc = "Notificações: log persistente" })
map("n", "<leader>sc", "<cmd>NvNotifyClear<CR>", { desc = "Notificações: limpar histórico" })
map("n", "<leader>st", "<cmd>NvNotifyTest<CR>", { desc = "Notificações: testar níveis" })
