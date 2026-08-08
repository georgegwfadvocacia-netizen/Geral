# Mapeamento do ambiente — Claude Code / GWF

Levantado em 2026-08-08. Este arquivo existe porque **não há memória entre sessões**:
o container é efêmero e reciclado por inatividade. Tudo que não estiver aqui (ou em
outro arquivo versionado) se perde quando a sessão encerra.

Ao acionar uma sessão nova, leia este arquivo primeiro.

---

## 1. Skills

Ficam em `~/.claude/skills/` (= `/root/.claude/skills/`). Dez pastas + `manifest.json`.

Três origens distintas — a diferença importa, porque só as do meio pertencem à conta:

### Próprias (4)

| Skill | Arquivos | Tam. | Aciona quando |
|---|---|---|---|
| `engenharia-eficiencia-maxima` | `SKILL.md` | 16K | Qualquer trabalho de código: escrever, refatorar, corrigir bug, mexer no sistema. Governança técnica — análise de risco antes de tocar em arquivo, opções com custo-benefício + recomendação. |
| `sistema-validacao-30d` | `SKILL.md`, `assets/checklist_diario.md`, `assets/relatorio_final_template.md`, `references/log_schema.md`, `references/queries_monitoramento.sql`, `references/resilience_patterns.md`, `references/security_checklist.md` | 44K | Estabilizar/auditar SaaS jurídico em produção para validação real. Stack Railway + Postgres + Next.js + N8N. Deliberadamente anti-escala. |
| `api-cnj-tjsp` | `SKILL.md` | 24K | Uso da API CNJ / TJSP. |
| `morning` | `SKILL.md`, `assets/` | 56K | Briefing matinal, sob pedido explícito. |

### Anthropic — documentos e utilidades (5)

| Skill | Notas | Tam. |
|---|---|---|
| `docx` | `SKILL.md` + `scripts/` | 1.3M |
| `pptx` | `SKILL.md` + `scripts/` | 1.3M |
| `xlsx` | `SKILL.md` + `scripts/` | 1.3M |
| `pdf` | `SKILL.md`, `FORMS.md`, `REFERENCE.md` + `scripts/` | 88K |
| `skill-creator` | `agents/`, `assets/`, `eval-viewer/`, `references/`, `scripts/` | 276K |

### Harness (1 em disco + embutidas)

`session-start-hook` está em disco mas **não** aparece no `ListSkills` — é do harness, não da conta.
Também embutidas, sem pasta: `code-review`, `simplify`, `dataviz`, `artifact-design`,
`artifact-diagramming`, `artifact-capabilities`, `update-config`, `claude-api`, `loop`,
`run`, `init`, `security-review`, `keybindings-help`, `fewer-permission-prompts`.

### O que o chat realmente sabe

Distinção que costuma confundir:

| Camada | Estado por sessão |
|---|---|
| Nomes + descrições das skills | Carregados no contexto no início. É por isso que o acionamento correto funciona. |
| Corpo dos `SKILL.md` | **Não** carregado. Entra no contexto só quando a skill é invocada. |
| Memória entre sessões | **Nenhuma.** Cada sessão começa em branco. |

---

## 2. Rede

Saída passa por proxy com allowlist. Hosts fora dela recebem `403` no CONNECT.

| Alvo | Resultado |
|---|---|
| DNS `gwfadvocacia.com.br` | Resolve → `108.179.193.33` |
| DNS `mail.gwfadvocacia.com.br` | Resolve → `108.179.193.30` |
| DNS `app.gwfadvocacia.com.br` | Resolve → Netlify (`gwf-jurimetria`) |
| HTTPS em qualquer host GWF | **Bloqueado** — 403 no CONNECT |
| Portas 22, 2222, 21, 3306, 5432, 2083 em `108.179.193.33` | **Todas bloqueadas** |
| Chaves em `~/.ssh` | Nenhuma (diretório vazio) |
| Credenciais GWF / cPanel / FTP | Nenhuma no ambiente |

Allowlist atual cobre apenas: Anthropic, npm, JSR, PyPI, crates.io, proxy.golang.org.

**Consequência prática:** não há acesso ao servidor de hospedagem. Deploy sai por
Netlify ou GitHub. Liberar domínios na allowlist do *environment* (claude.ai/code)
resolveria HTTPS — mas SSH e FTP são bloqueados por porta, não por domínio, e não voltam.

---

## 3. Repositórios GitHub (13, todos com push)

| Repo | Último push | Visib. |
|---|---|---|
| `cockpitjuridico` | 2026-08-08 | privado |
| `cockpitjuridico-legado-pre-lgpd` | 2026-07-30 | privado, arquivado |
| `Geral` | 2026-07-10 | público |
| `crmpuzz-machine` | 2026-07-07 | privado |
| `plataforma-juridica` | 2026-07-01 | privado |
| `desktop-tutorial` | 2026-06-29 | privado |
| `oraculo` | 2026-06-25 | privado |
| `gwf-radar-distribuicao` | 2026-06-23 | privado |
| `auditor-adquirentes-gwf` | 2026-05-29 | privado |
| `gwf-oracle-backend` | 2026-05-28 | privado |
| `gwf-dashboard` | 2026-05-27 | privado |
| `gwf-jurimetria-pro` | 2026-04-22 | privado |
| `mdc-assets` | 2026-04-20 | público |

Sessões web abrem escopadas a **um** repo. Os demais entram via `add_repo`.
Este repositório (`Geral`) tinha apenas um `README.md` — não é onde o código mora.

---

## 4. Netlify (8 sites)

Conta `george.gwfadvocacia@gmail.com`, team `69b69490c1a75f60ac26626e`.

| Site | URL | Plano |
|---|---|---|
| `gwf-jurimetria` | **`app.gwfadvocacia.com.br`** | dev |
| `plataforma-juridica` | `plataforma-juridica.netlify.app` | pro |
| `arsenal-gwf` | `arsenal-gwf.netlify.app` | pro |
| `painel-arsenal` | `painel-arsenal.netlify.app` | pro |
| `gwf-acompanhamento-trafego` | `gwf-acompanhamento-trafego.netlify.app` | pro |
| `gw-revisional-espelho` | `gw-revisional-espelho.netlify.app` | pro |
| `heroic-meerkat-141239` | `heroic-meerkat-141239.netlify.app` | pro |
| `clinquant-hotteok-2a3359` | `clinquant-hotteok-2a3359.netlify.app` | pro |

Leitura e deploy disponíveis pelo conector.

---

## 5. Conectores MCP

| Conector | Estado |
|---|---|
| Netlify | Ativo, verificado |
| GitHub | Ativo, verificado |
| Canva | Ativo |
| Gmail | Ativo |
| Descript, Gamma, Supabase | Reconectam sob demanda; caem por inatividade |

Um conector exige autorização OAuth e não pode ser autorizado em sessão não-interativa —
precisa ser feito nas configurações de conectores do claude.ai.

---

## 6. Ferramentas locais

`git`, `curl`, `jq`, `python3` (3.11.15), `psql`, Chromium + Playwright
(`PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers`).

**Ausentes:** `ssh`, `sftp`, `mysql`. Sem cliente SSH — acesso shell a servidor externo
não é viável daqui nem com a rede liberada.
