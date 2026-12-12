-- capshell: troca a waybar do HyDE pela barra capshell (Quickshell).
-- Carregado pelo ~/.config/hypr/hyprland.lua com:  pcall(require, "capshell")
-- Para desligar: apague aquela linha (ou rode "capshell use-waybar").

local bin = os.getenv("HOME") .. "/.local/bin/capshell"

-- No login o HyDE roda hyde.config.start.bar; em vez da waybar, sobe a barra
-- escolhida (capshell por padrao, ou a waybar se voce rodou "capshell use-waybar").
if hyde and hyde.config and hyde.config.start then
	hyde.config.start.bar = bin .. " autostart"
end

local ns = "^(capshell-bar|capshell-popup)$"

-- desfoque atras das pilulas e paineis (so onde ha pixel visivel)
hl.layer_rule({
	name = "capshell_blur",
	match = { namespace = ns },
	blur = true,
})
hl.layer_rule({
	name = "capshell_ignore_alpha",
	match = { namespace = ns },
	ignore_alpha = 0,
})
-- os paineis ja animam sozinhos; sem isso o Hyprland animaria a camada inteira
hl.layer_rule({
	name = "capshell_popup_no_anim",
	match = { namespace = "^(capshell-popup)$" },
	no_anim = true,
})
