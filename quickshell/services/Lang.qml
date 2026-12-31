pragma Singleton
import QtQuick
import Quickshell

// Interface strings in English and Portuguese. "language" in config.json picks one;
// "auto" follows $LANG.
Singleton {
    id: root

    readonly property string code: {
        const c = Config.get("language");
        if (c === "pt" || c === "en")
            return c;
        const env = (Quickshell.env("LC_MESSAGES") || Quickshell.env("LANG") || "en");
        return env.toLowerCase().startsWith("pt") ? "pt" : "en";
    }
    readonly property var locale: Qt.locale(code === "pt" ? "pt_BR" : "en_US")

    readonly property var pt: ({
            "Overview": "Visão geral",
            "Media": "Mídia",
            "Performance": "Desempenho",
            "Weather": "Clima",
            "Settings": "Ajustes",
            "Now playing": "Tocando agora",
            "Paused": "Pausado",
            "Nothing playing": "Nada tocando",
            "Open a player or YouTube Music in the browser": "Abra um player ou o YouTube Music no navegador",
            "Sources": "Fontes",
            "Authentication cancelled": "Autenticação cancelada",
            "OpenVPN failed to start": "O OpenVPN não iniciou",
            "Tunnel did not come up": "O túnel não subiu",
            "OpenVPN exited": "O OpenVPN encerrou",
            "Disconnect": "Desconectar",
            "Whole system": "Sistema todo",
            "Automatic": "Automático",
            "Terminal": "Terminal",
            "Same as bar": "Igual à barra",
            "Custom color": "Cor personalizada",
            "Cancel": "Cancelar",
            "Pick a color": "Escolher cor",
            "Pick from the screen": "Pegar da tela",
            "Administrator password": "Senha de administrador",
            "Wrong password, try again": "Senha incorreta, tente de novo",
            "To disconnect the VPN": "Para desconectar a VPN",
            "To connect": "Para conectar",
            "Accent": "Destaque",
            "Background": "Fundo",
            "Tinted": "Tingido",
            "Black": "Preto",
            "e.g.": "ex.:",
            "Apply": "Aplicar",
            "Bar colors": "Cores da barra",
            "Wallbash mode": "Modo do wallbash",
            "Blue": "Azul", "Cyan": "Ciano", "Teal": "Verde-água", "Green": "Verde", "Lime": "Lima",
            "Amber": "Âmbar", "Orange": "Laranja", "Red": "Vermelho", "Pink": "Rosa", "Magenta": "Magenta",
            "Purple": "Roxo", "Silver": "Prata",
            "album art": "capa do álbum",
            "Online": "Aberto",
            "Not running": "Fechado",
            "Voice connected": "Em chamada de voz",
            "Mute buttons act on this PC": "Mudo e surdo valem só aqui",
            "No messages yet": "Nenhuma mensagem ainda",
            "New notifications show up here": "As notificações novas aparecem aqui",
            "Open Discord": "Abrir Discord",
            "Open Telegram": "Abrir Telegram",
            "Clear": "Limpar",
            "Wi-Fi": "Wi-Fi",
            "Ethernet": "Ethernet",
            "Network": "Rede",
            "Networks": "Redes",
            "Connected": "Conectado",
            "Disconnected": "Desconectado",
            "Connecting…": "Conectando…",
            "Password": "Senha",
            "Connect": "Conectar",
            "Network settings": "Configurações de rede",
            "No Wi-Fi adapter": "Sem placa Wi-Fi",
            "Wi-Fi is off": "Wi-Fi desligado",
            "VPN": "VPN",
            "Profiles": "Perfis",
            "Active tunnels": "Túneis ativos",
            "read only": "só leitura",
            "No VPN profiles in NetworkManager": "Nenhum perfil de VPN no NetworkManager",
            "VPN settings": "Configurações de VPN",
            "Not connected": "Desconectado",
            "Bluetooth": "Bluetooth",
            "Devices": "Dispositivos",
            "Paired": "Pareado",
            "Bluetooth is off": "Bluetooth desligado",
            "No paired devices": "Nenhum dispositivo pareado",
            "Bluetooth settings": "Configurações de Bluetooth",
            "Sound": "Som",
            "Output": "Saída",
            "Active": "Ativo",
            "Sound settings": "Configurações de som",
            "Focus": "Foco",
            "Night light": "Luz noturna",
            "Airplane": "Modo avião",
            "Caffeine": "Cafeína",
            "Awake": "Acordado",
            "On": "Ligado",
            "Off": "Desligado",
            "Brightness": "Brilho",
            "Gamma": "Gama",
            "Volume": "Volume",
            "Microphone": "Microfone",
            "Humidity": "Umidade",
            "Wind": "Vento",
            "Sunset": "Pôr do sol",
            "Visibility": "Visibilidade",
            "Today": "Hoje",
            "Now": "Agora",
            "feels like": "sensação de",
            "Weather unavailable": "Clima indisponível",
            "GPU temp": "Temp. GPU",
            "CPU temp": "Temp. CPU",
            "Memory": "Memória",
            "Usage": "Uso",
            "Total": "Total",
            "Storage": "Armazenamento",
            "up": "ligado há",
            "Animations": "Animações",
            "Select animation": "Escolher animação",
            "Wallpaper": "Papel de parede",
            "Select wallpaper": "Escolher papel de parede",
            "Next wallpaper": "Próximo papel de parede",
            "Previous wallpaper": "Papel de parede anterior",
            "Random wallpaper": "Papel de parede aleatório",
            "Theme": "Tema",
            "Select theme": "Escolher tema",
            "Next theme": "Próximo tema",
            "Previous theme": "Tema anterior",
            "More themes": "Mais temas",
            "Bar": "Barra",
            "Reload capshell": "Recarregar capshell",
            "Back to Waybar": "Voltar para a Waybar",
            "Edit config": "Editar configuração",
            "Workflows": "Fluxos de trabalho",
            "Select workflow": "Escolher fluxo",
            "Lockscreen": "Tela de bloqueio",
            "Select lockscreen": "Escolher tela de bloqueio",
            "Eye care": "Cuidado com os olhos",
            "Hyprsunset": "Hyprsunset",
            "Temperature": "Temperatura",
            "Shaders": "Shaders",
            "Keybinds": "Atalhos",
            "About HyDE": "Sobre o HyDE",
            "App launcher": "Abrir apps",
            "Desktop": "Área de trabalho",
            "Default": "Padrão",
            "Speakers": "Alto-falantes",
            "Headphones": "Fones",
            "System tray": "Bandeja",
            "Discord": "Discord",
            "Telegram": "Telegram",
            "Messages": "Mensagens"
        })

    function tr(s) {
        return root.code === "pt" ? (pt[s] ?? s) : s;
    }

    // Open-Meteo WMO code -> text
    function weatherText(wmo) {
        const en = {
            0: "Clear", 1: "Mostly clear", 2: "Partly cloudy", 3: "Cloudy", 45: "Fog", 48: "Fog",
            51: "Drizzle", 53: "Drizzle", 55: "Drizzle", 56: "Freezing drizzle", 57: "Freezing drizzle",
            61: "Light rain", 63: "Rain", 65: "Heavy rain", 66: "Freezing rain", 67: "Freezing rain",
            71: "Light snow", 73: "Snow", 75: "Heavy snow", 77: "Snow grains",
            80: "Showers", 81: "Showers", 82: "Heavy showers", 85: "Snow showers", 86: "Snow showers",
            95: "Thunderstorm", 96: "Thunderstorm", 99: "Thunderstorm"
        };
        const ptx = {
            0: "Céu limpo", 1: "Quase limpo", 2: "Parcialmente nublado", 3: "Nublado", 45: "Neblina", 48: "Neblina",
            51: "Garoa", 53: "Garoa", 55: "Garoa", 56: "Garoa congelante", 57: "Garoa congelante",
            61: "Chuva fraca", 63: "Chuva", 65: "Chuva forte", 66: "Chuva congelante", 67: "Chuva congelante",
            71: "Neve fraca", 73: "Neve", 75: "Neve forte", 77: "Neve",
            80: "Pancadas de chuva", 81: "Pancadas de chuva", 82: "Temporal", 85: "Neve", 86: "Neve",
            95: "Trovoadas", 96: "Trovoadas", 99: "Trovoadas"
        };
        return (root.code === "pt" ? ptx : en)[wmo] ?? "";
    }
}
