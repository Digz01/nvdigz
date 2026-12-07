if not vim.g.neovide then
  return
end

-- Fonte
vim.o.guifont = "JetBrainsMono Nerd Font:h11.7"

-- Escala
vim.g.neovide_scale_factor = 1.0

-- Animação do cursor
vim.g.neovide_cursor_animation_length = 0.12
vim.g.neovide_cursor_trail_size = 0.8
vim.g.neovide_cursor_animate_in_insert_mode = true
vim.g.neovide_cursor_vfx_mode = ""

-- Animação de scroll
vim.g.neovide_scroll_animation_length = 0.20
vim.g.neovide_scroll_animation_far_lines = 3

-- Animação de janela
vim.g.neovide_position_animation_length = 0.15

-- Aparência
vim.g.neovide_padding_top = 25
vim.g.neovide_padding_bottom = 8
vim.g.neovide_padding_left = 8
vim.g.neovide_padding_right = 8
vim.g.neovide_hide_mouse_when_typing = true
