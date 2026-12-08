#!/bin/bash

# Limites configuráveis
LIMITE_ALTO=85
LIMITE_BAIXO=20

# Obtém o caminho da bateria e lê os dados
BAT_PATH=$(upower -e | grep BAT | head -n 1)
STATUS=$(upower -i "$BAT_PATH" | awk '/state:/ {print $2}')
NIVEL=$(upower -i "$BAT_PATH" | awk '/percentage:/ {print $2}' | tr -d '%')

# Alerta de carga alta (quando conectado na tomada)
if [ "$STATUS" = "charging" ] && [ "$NIVEL" -ge "$LIMITE_ALTO" ]; then
    notify-send -u normal -i battery-full "Bateria em ${NIVEL}%" "Já pode desconectar o carregador para preservar a vida útil."
fi

# Alerta de carga baixa (quando na bateria)
if [ "$STATUS" = "discharging" ] && [ "$NIVEL" -le "$LIMITE_BAIXO" ]; then
    notify-send -u critical -i battery-caution "Bateria fraca (${NIVEL}%)" "Conecte o carregador agora."
fi

# teste sync
# outra alteracao
