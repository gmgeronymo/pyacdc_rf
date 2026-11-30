# pyACDC RF

Programa para medição da diferença RF-AC de conversores térmicos (TVCs),
controlando instrumentos via GPIB.

## Funcionalidades

- Medição automática da diferença RF-AC em múltiplas frequências
- Ciclos de medição configuráveis: `RF-AC-RF-AC-RF` ou `AC-RF-AC`
- Critério de exclusão por Delta configurável
- Suporte a sensor BME280 (temperatura, umidade, pressão) — opcional
- Dois voltímetros configuráveis (2182A, 182A e genéricos)
- Fontes AC/RF: modo compartilhado (33600A, 2 canais) ou separado (5700A + 33600A)
- Registro em CSV com todas as leituras, dados ambientais e informações dos TVCs
- Autenticação por token REST

## Arquitetura de execução

O sistema funciona em três modos:

| Modo | Descrição | Onde roda |
|------|-----------|-----------|
| `backend` | Serviço de medição com API REST | Raspberry Pi (conectado aos instrumentos) |
| `tui` | Interface de terminal com painéis | Qualquer computador na rede |
| `web` | Interface web responsiva | Qualquer computador com navegador |

A medição **só inicia** mediante comando enviado por um frontend.

```
┌────────────┐   HTTP/REST    ┌──────────────┐
│  Backend   │◄──────────────►│  TUI / Web   │
│  (RPi)     │                │  (PC remoto) │
└────────────┘                └──────────────┘
```

## Instalação

```bash
pip install -r requirements.txt
```

Para BME280:

```bash
pip install -r requirements-bme280.txt
```

## Uso rápido

Os scripts usam variáveis de ambiente ou um arquivo `.env` (veja
`.env.example`). Copie e ajuste:

```bash
cp .env.example .env
```

### Backend (Raspberry Pi)

No Raspberry Pi (máquina conectada aos instrumentos):

```bash
./start_backend.sh
```

Equivalente a:

```bash
python3 pyacdc.py --mode backend --host 0.0.0.0 --port 8000
```

O backend fica disponível em `http://IP_DO_RPI:8000`.

### TUI (qualquer PC na rede)

```bash
python3 pyacdc.py --mode tui --server http://IP_DO_RPI:8000
```

### Web (qualquer PC na rede)

```bash
./start_web.sh
```

O servidor e o token vêm de `PYACDC_SERVER` e `PYACDC_TOKEN` (no `.env` ou no
ambiente). Equivalente a:

```bash
python3 pyacdc.py --mode web --host 0.0.0.0 --port 9090 --server http://IP_DO_RPI:8000 --token SEU_TOKEN_AQUI
```

Abra `http://IP_DO_PC2:9090` no navegador.

## Configuração

Arquivo `config.ini` com seções:

- `[Instruments]` — modelos dos voltímetros
- `[Sources]` — modo e modelos das fontes
- `[GPIB]` — endereços GPIB
- `[Measurement Config]` — parâmetros de medição
- `[Misc]` — observações e BME280
- `[TVC]` — dados dos conversores térmicos
- `[Security]` — token de autenticação

### Geração e uso do token

O token protege a API REST do backend. Se ficar vazio, a autenticação fica
desabilitada.

1. Gere um token aleatório:

   ```bash
   python3 -c "import secrets; print(secrets.token_urlsafe(32))"
   ```

   Alternativa com OpenSSL:

   ```bash
   openssl rand -hex 32
   ```

2. No Raspberry Pi, coloque o valor gerado em `config.ini`, na seção
   `[Security]`:

   ```ini
   [Security]
   token = SEU_TOKEN_AQUI
   ```

3. Reinicie o backend (`./start_backend.sh`). Ele passa a exigir o header
   `X-Auth-Token` em todas as requisições.

4. Nos frontends, informe o **mesmo** token:

   - Web: defina `PYACDC_TOKEN` (e `PYACDC_SERVER`) no `.env` ou no
     ambiente antes de rodar `./start_web.sh`.
   - TUI: `python3 pyacdc.py --mode tui --server http://IP_DO_RPI:8000 --token SEU_TOKEN_AQUI`

Mesmo usando os scripts `start_backend.sh` / `start_web.sh`, o token precisa
estar igual nos dois lados. Se aparecer erro de autenticação, confira o
`[Security]/token` do `config.ini` do backend e o `PYACDC_TOKEN` do frontend.

## Documentação detalhada

Consulte [USO_BACKEND_TUI_WEB.md](USO_BACKEND_TUI_WEB.md) para instruções
completas de instalação, configuração e operação dos modos backend, TUI e Web.

## Dependências

- numpy
- pyvisa + pyvisa-py
- rich
- flask
- requests
- smbus2 + RPi.bme280 (opcional)

## Licença

Este projeto é distribuído sob a licença GNU General Public License v2.0 (GPLv2).
Consulte o arquivo `LICENSE` para o texto completo.
