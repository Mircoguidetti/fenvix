"""Aggancio tra il Claude Agent SDK (Python) e fenvixd.

Piano: docs/memos/aggancio-sdk-claude-piano.md ("Disegno finale dopo il 3° giro").

Uso:
    fx = FenvixHooks("sb-123", "/run/fenvixd.sock", strumenti_sandbox={"Bash", "mcp__sandbox__run"})
    options = ClaudeAgentOptions(hooks=fx.hooks(), ...)

Regole:
- Escono solo il comando (dormi/sveglia) e il nome della sandbox. Mai prompt, argomenti o risultati.
- Gli hook ritornano sempre {}; l'unica eccezione è l'annullamento da parte dell'SDK (CancelledError).
- Un solo "lavoratore" asyncio per sandbox parla con fenvixd: i comandi escono uno alla volta, nell'ordine giusto.
- Lo stato voluto si ricalcola a ogni evento: `sveglia` se c'è uno strumento in corso o lavoro in sottofondo,
  altrimenti `dormi`. Si mandano sempre (fenvixd li tratta come idempotenti), senza fidarsi di uno stato ricordato.
- Se fenvixd non risponde, l'agente va avanti lo stesso (scelta del piano, regola 1): lo strumento può partire su una
  sandbox addormentata o, con la variante F, congelata. Lo dice un messaggio d'errore e il contatore `errori`.
- Un oggetto vale per un solo ciclo asyncio alla volta; se il ciclo cambia (un `asyncio.run` per ogni domanda),
  lo stato interno del ciclo vecchio si ricrea.
"""
import asyncio
import json
import logging
import re
import uuid

log = logging.getLogger("fenvix_hooks")

_NOME_OK = re.compile(r"^[A-Za-z0-9_-]{1,128}$")
# nomi degli strumenti: niente '|' né altri caratteri speciali, perché finiscono uniti con '|' nel filtro del matcher
_STRUMENTO_OK = re.compile(r"^[A-Za-z0-9_-]{1,256}$")
_PRINCIPALE = None  # agent_id dell'agente principale (gli hook non ne hanno uno)


class FenvixHooks:
    def __init__(self, sandbox, percorso_socket, strumenti_sandbox,
                 t_dormi=1.0, t_sveglia=2.0, t_riprova=5.0, t_attesa=20.0):
        if not isinstance(sandbox, str) or not _NOME_OK.match(sandbox):
            raise ValueError("nome sandbox non valido: solo lettere, numeri, '-' e '_'")
        strumenti = set(strumenti_sandbox or ())
        if not strumenti:
            raise ValueError("serve l'elenco degli strumenti che girano nella sandbox")
        for s in strumenti:
            if not isinstance(s, str) or not _STRUMENTO_OK.match(s):
                raise ValueError(f"nome strumento non valido: {s!r}")
        self.sandbox = sandbox
        self.percorso = percorso_socket
        self.strumenti = frozenset(strumenti)
        self.t_dormi, self.t_sveglia, self.t_riprova, self.t_attesa = t_dormi, t_sveglia, t_riprova, t_attesa

        self._in_corso = {}           # tool_use_id -> agent_id (None = agente principale)
        self._stato = "sconosciuto"    # ultimo esito: "sveglia" | "dorme" | "sconosciuto" (solo per log e prove)
        self._sottofondo = False       # lavoro lanciato in sottofondo nella sandbox (Bash run_in_background)
        self._evento = 0               # numero dell'ultimo evento
        self._fatto = 0                # ultimo evento già trattato dal lavoratore
        self._attese = []              # (numero evento, future) dei PreToolUse che aspettano la sveglia
        self._spinta = None            # asyncio.Event, creato nel ciclo dell'agente
        self._lavoratore = None
        self._ciclo = None             # ciclo asyncio a cui appartengono _spinta, _attese e _lavoratore
        self.errori = 0                # contatore per le prove e i log

    # ---------------- per ClaudeAgentOptions ----------------
    def hooks(self):
        from claude_agent_sdk import HookMatcher  # import qui: il modulo si prova anche senza SDK
        filtro = "|".join(sorted(self.strumenti))
        return {
            "UserPromptSubmit": [HookMatcher(hooks=[self.su_prompt])],
            "PreToolUse": [HookMatcher(matcher=filtro, hooks=[self.prima_strumento])],
            "PostToolUse": [HookMatcher(matcher=filtro, hooks=[self.dopo_strumento])],
            "PostToolUseFailure": [HookMatcher(matcher=filtro, hooks=[self.dopo_strumento])],
            "Stop": [HookMatcher(hooks=[self.su_stop])],
            "SubagentStop": [HookMatcher(hooks=[self.su_stop_sotto_agente])],
        }

    async def chiudi(self):
        # prima si lascia finire l'ultimo comando (di solito il dormi dopo Stop), con un limite
        fine = asyncio.get_running_loop().time() + self.t_dormi + 0.5
        while (self._lavoratore is not None and not self._lavoratore.done() and self._fatto < self._evento
               and asyncio.get_running_loop().time() < fine):
            await asyncio.sleep(0.01)
        if self._lavoratore is not None:
            self._lavoratore.cancel()
            try:
                await self._lavoratore
            except asyncio.CancelledError:
                pass
            self._lavoratore = None
        self._libera_tutti()

    # ---------------- hook ----------------
    async def su_prompt(self, dati, tool_use_id, contesto):
        try:
            self._spingi()
        except Exception as e:
            self._errore("UserPromptSubmit", e)
        return {}

    async def prima_strumento(self, dati, tool_use_id, contesto):
        try:
            if not self._nostro(dati):
                return {}
            # senza id (non previsto dai tipi dell'SDK) si usa una chiave nuova: resta sveglia fino a Stop
            tid = dati.get("tool_use_id") or tool_use_id or ("senza-id-" + uuid.uuid4().hex)
            # aggiornato prima di ogni await
            self._in_corso[tid] = dati.get("agent_id", _PRINCIPALE)
            n = self._spingi()
            fut = asyncio.get_running_loop().create_future()
            self._attese.append((n, fut))
        except Exception as e:
            self._errore("PreToolUse", e)
            return {}
        try:
            # shield: se l'SDK annulla l'hook, il lavoratore manda comunque la sveglia
            await asyncio.wait_for(asyncio.shield(fut), self.t_attesa)
        except TimeoutError:
            self._errore("PreToolUse", TimeoutError("sveglia non confermata in tempo"))
        return {}

    async def dopo_strumento(self, dati, tool_use_id, contesto):
        try:
            if not self._nostro(dati):
                return {}
            tid = dati.get("tool_use_id") or tool_use_id
            sottofondo = bool((dati.get("tool_input") or {}).get("run_in_background"))
            if sottofondo:
                # il comando continua dopo PostToolUse: la sandbox resta sveglia finché uno Stop non dice
                # che il lavoro in sottofondo è finito
                self._sottofondo = True
            if tid in self._in_corso:
                del self._in_corso[tid]
                self._spingi()
            elif sottofondo:
                self._spingi()
            # strumento già tolto (azzeramento): niente da fare
        except Exception as e:
            self._errore("PostToolUse", e)
        return {}

    async def su_stop(self, dati, tool_use_id, contesto):
        try:
            for tid in [t for t, a in self._in_corso.items() if a is _PRINCIPALE]:
                del self._in_corso[tid]
            self._aggiorna_sottofondo(dati)
            self._spingi()
        except Exception as e:
            self._errore("Stop", e)
        return {}

    async def su_stop_sotto_agente(self, dati, tool_use_id, contesto):
        try:
            aid = dati.get("agent_id")
            if aid is not None:
                for tid in [t for t, a in self._in_corso.items() if a == aid]:
                    del self._in_corso[tid]
            self._aggiorna_sottofondo(dati)
            self._spingi()
        except Exception as e:
            self._errore("SubagentStop", e)
        return {}

    # ---------------- interno ----------------
    def _nostro(self, dati):
        return dati.get("tool_name") in self.strumenti  # confronto esatto, oltre al filtro del matcher

    def _aggiorna_sottofondo(self, dati):
        """Stop e SubagentStop elencano il lavoro in sottofondo di tutta la sessione (`background_tasks`, types.py).
        Si torna a dormire solo se l'elenco c'è e contiene soltanto sotto-agenti (i loro strumenti si contano a
        parte); qualsiasi altro tipo (shell, monitor, workflow, tipi nuovi) o elenco mancante: si resta svegli."""
        compiti = dati.get("background_tasks")
        if isinstance(compiti, list):
            self._sottofondo = any(not (isinstance(c, dict) and c.get("type") == "subagent") for c in compiti)

    def _libera_tutti(self):
        for (_, f) in self._attese:
            if f.done() or f.get_loop().is_closed():
                continue
            try:
                if f.get_loop() is asyncio.get_running_loop():
                    f.set_result(None)
                else:
                    f.get_loop().call_soon_threadsafe(lambda f=f: f.done() or f.set_result(None))
            except RuntimeError:  # nessun ciclo in corso
                f.get_loop().call_soon_threadsafe(lambda f=f: f.done() or f.set_result(None))
        self._attese = []

    def _spingi(self):
        ciclo = asyncio.get_running_loop()
        if ciclo is not self._ciclo:
            # ciclo nuovo (o primo): gli oggetti del ciclo vecchio non si possono usare
            vecchio = self._lavoratore
            if vecchio is not None and not vecchio.done() and not vecchio.get_loop().is_closed():
                vecchio.get_loop().call_soon_threadsafe(vecchio.cancel)
            self._libera_tutti()
            self._ciclo = ciclo
            self._spinta = asyncio.Event()
            self._lavoratore = None
        if self._lavoratore is None or self._lavoratore.done():
            self._lavoratore = ciclo.create_task(self._lavora())
        self._evento += 1
        self._spinta.set()
        return self._evento

    async def _lavora(self):
        while True:
            sveglia_ok = False
            n = None
            try:
                await self._spinta.wait()
                self._spinta.clear()
                n = self._evento
                if self._in_corso or self._sottofondo:
                    ok = await self._manda("sveglia", self.t_sveglia)
                    if not ok:
                        ok = await self._manda("sveglia", self.t_riprova)
                    if not ok:
                        log.error("fenvix: sveglia fallita due volte per la sandbox %s", self.sandbox)
                    self._stato = "sveglia" if ok else "sconosciuto"
                    sveglia_ok = ok
                else:
                    ok = await self._manda("dormi", self.t_dormi)
                    self._stato = "dorme" if ok else "sconosciuto"
            except asyncio.CancelledError:
                raise
            except Exception as e:  # il lavoratore non deve mai morire
                self._stato = "sconosciuto"
                self._errore("lavoratore", e)
            finally:
                if n is not None:
                    self._fatto = n
                    resta = []
                    for (m, f) in self._attese:
                        # una sveglia riuscita copre anche gli strumenti arrivati durante il giro: finché sono nel
                        # conto non parte nessun dormi. Dopo un dormi o una sveglia fallita, aspetta il giro suo.
                        if m <= n or sveglia_ok:
                            if not f.done():
                                f.set_result(None)
                        else:
                            resta.append((m, f))
                    self._attese = resta

    async def _manda(self, comando, tempo):
        w = None
        try:
            async with asyncio.timeout(tempo):
                r, w = await asyncio.open_unix_connection(self.percorso)
                w.write(f"{comando} {self.sandbox}\n".encode())
                await w.drain()
                riga = await r.readline()
            json.loads(riga)  # risposta vuota (fenvixd in errore) -> JSONDecodeError
            return True
        except (OSError, TimeoutError, ValueError) as e:  # ValueError comprende JSONDecodeError e UnicodeDecodeError
            self._errore(comando, e)
            return False
        finally:
            if w is not None:
                w.close()
                try:
                    await asyncio.wait_for(w.wait_closed(), 0.1)
                except (OSError, TimeoutError):
                    pass

    def _errore(self, dove, e):
        self.errori += 1
        log.warning("fenvix %s sandbox=%s: %s", dove, self.sandbox, type(e).__name__)
