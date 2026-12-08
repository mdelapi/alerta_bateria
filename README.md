markdown
# Monitor de Bateria e Preservação de Vida Útil (Ubuntu / Dell Inspiron 5570)

Documentação técnica e script de automação em Shell (`bash`) para monitoramento de carga, saúde da bateria e alertas visuais no Ubuntu Linux, implementado após a substituição da bateria original (42 Wh) de um notebook **Dell Inspiron 5570**. Este projeto está versionado e disponível no **GitHub** para consulta e reutilização.

---

## 📋 Contexto e Diagnóstico de Hardware

Após a substituição física da bateria interna, foram executados os seguintes passos de validação:

1. **Ajuste de BIOS (`F2`):** Correção de data e hora (*Time-of-day not set*) após a desconexão da alimentação principal.
2. **Revisão Física:** Verificação do encaixe firme do cabo *flat* da bateria na placa-mãe e do conector da fonte (*DC Jack*).
3. **Validação de Integridade (`upower`):** Confirmação da capacidade real e saúde da nova célula via terminal.

### Comando de Verificação de Saúde
```bash
upower -i $(upower -e | grep BAT) | grep -E "state|energy-full|capacity|percentage"
```

**Parâmetros esperados para bateria íntegra:**
* `energy-full-design`: `41.9976 Wh`
* `energy-full`: `41.9976 Wh`
* `capacity`: `100%` (`Normal`)

---

## ⚙️ Script de Alerta Automático (`alerta_bateria.sh`)

Para evitar o estresse químico das células de íons de lítio e prolongar a vida útil do componente, o script monitora o estado de carga e dispara notificações nativas (`notify-send`) ao atingir limites pré-configurados (**20% a 85%**).

### Código do Script (`alerta_bateria.sh`)

```bash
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
```

---

## 🚀 Instalação e Agendamento (`cron`)

### 1. Clonando do GitHub e Configurando Permissão
```bash
git clone https://github.com
cd seu-repositorio
cp alerta_bateria.sh ~/alerta_bateria.sh
chmod +x ~/alerta_bateria.sh
```
*(Substitua `seu-usuario/seu-repositorio` pelo endereço real do seu repositório no GitHub).*

### 2. Configuração no Crontab
Abra o agendador de tarefas do usuário:
```bash
crontab -e
```

Adicione a linha abaixo ao final do arquivo para execução a cada **5 minutos**, garantindo o acesso ao barramento gráfico da sessão do usuário:
```text
*/5 * * * * DISPLAY=:0 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/\$(id -u)/bus /home/milap/alerta_bateria.sh
```

---

## 🔋 Boas Práticas de Manutenção

* **Operação Diária:** Manter o nível de carga entre **20% e 85%** minimiza a degradação das células.
* **Calibração Mensal:** Realizar um ciclo completo (carregar até **100%** e descarregar até **15%**) uma vez por mês para manter a leitura do controlador precisa.
* **Configuração do Sistema:** Caso utilize o equipamento majoritariamente na tomada, recomenda-se ativar a opção *Preserve Battery Health* nas configurações de energia do Ubuntu.
