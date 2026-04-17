# Painel de Configuração

Script em PowerShell desenvolvido para automatizar tarefas básicas de configuração em estações Windows, reduzindo retrabalho no dia a dia de suporte técnico.

---

## Objetivo

Facilitar a padronização de máquinas em ambiente corporativo, aplicando configurações comuns de forma rápida e automatizada.

---

## Funcionalidades

O script realiza as seguintes ações:

* Ajusta o plano de energia para nunca suspender o computador
* Desativa notificações da central do Windows
* Desativa a descoberta automática de impressoras na rede
* Gerencia o Windows Update (ativar/desativar com confirmação)
* Gera log das ações realizadas

---

## 📂 Log

O script gera um log em:

```
C:\Temp\painel_ti_log.txt
```

Contém:

* Data e hora
* Ações realizadas
* Possíveis erros

---

## Observações

* Algumas configurações (como Windows Update) podem ser sobrescritas por políticas de domínio (GPO).
* Recomendado uso em ambiente controlado ou para suporte técnico.
* Necessário executar como administrador.

---

## Tecnologias utilizadas

* PowerShell
* Registro do Windows
* Serviços do sistema (Windows Update)

---

## Autor

Projeto desenvolvido por Aristides Evangelista Neto.