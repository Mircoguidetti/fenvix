"""Prove 1-4 del piano docs/memos/aggancio-sdk-claude-piano.md (senza chiave API).

Avvio: /tmp/venv-a/bin/python -m unittest -v test_fenvix_hooks   (dalla cartella lab/exp12-aggancio-sdk)
Gli input degli hook sono costruiti con le chiavi obbligatorie dei tipi dell'SDK installato (controllate).
"""
import asyncio
import json
import math
import logging
import os
import statistics
import subprocess
import sys
import tempfile
import time
import unittest

from claude_agent_sdk import HookMatcher
from claude_agent_sdk import types as T

from fenvix_hooks import FenvixHooks

QUI = os.path.dirname(os.path.abspath(__file__))
FENVIXD = os.path.join(QUI, "..", "exp9-densita-vera", "script", "fenvixd.py")
BASE = dict(session_id="s1", transcript_path="/tmp/t.jsonl", cwd="/tmp")


def ingresso(tipo, **kw):
    d = dict(BASE, **kw)
    classe = {"UserPromptSubmit": T.UserPromptSubmitHookInput, "PreToolUse": T.PreToolUseHookInput,
              "PostToolUse": T.PostToolUseHookInput, "PostToolUseFailure": T.PostToolUseFailureHookInput,
              "Stop": T.StopHookInput, "SubagentStop": T.SubagentStopHookInput}[tipo]
    d["hook_event_name"] = tipo
    mancano = set(classe.__required_keys__) - set(d)
    assert not mancano, f"{tipo}: mancano {mancano}"
    return d


def pre(tid, nome="Bash", **kw):
    return ingresso("PreToolUse", tool_name=nome, tool_input={"command": "x"}, tool_use_id=tid, **kw), tid


def post(tid, nome="Bash", **kw):
    return ingresso("PostToolUse", tool_name=nome, tool_input={"command": "x"}, tool_response="ok",
                    tool_use_id=tid, **kw), tid


def fallito(tid, nome="Bash"):
    return ingresso("PostToolUseFailure", tool_name=nome, tool_input={}, tool_use_id=tid, error="e"), tid


PROMPT = ingresso("UserPromptSubmit", prompt="ciao")
STOP = ingresso("Stop", stop_hook_active=False)


def stop_sotto(aid):
    return ingresso("SubagentStop", stop_hook_active=False, agent_id=aid,
                    agent_transcript_path="/tmp/a.jsonl", agent_type="general")


class FintoFenvixd:
    """Server unix che registra i comandi. ritardo: secondi per comando; muto: non risponde mai."""

    def __init__(self, percorso, ritardo=None, muto=False):
        self.percorso, self.ritardo, self.muto = percorso, ritardo or {}, muto
        self.comandi = []
        self.srv = None

    async def _gestisci(self, r, w):
        riga = (await r.readline()).decode().split()
        self.comandi.append(riga)
        if self.muto:
            await asyncio.sleep(3600)
        await asyncio.sleep(self.ritardo.get(riga[0], 0))
        w.write(b"null\n")
        await w.drain()
        w.close()

    async def __aenter__(self):
        self.srv = await asyncio.start_unix_server(self._gestisci, self.percorso)
        return self

    async def __aexit__(self, *a):
        self.srv.close()

    def solo_cmd(self):
        return [c[0] for c in self.comandi]


class Base(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.sock = os.path.join(self.dir, "f.sock")

    async def asyncTearDown(self):
        if hasattr(self, "fx"):
            await self.fx.chiudi()

    def nuovo(self, **kw):
        self.fx = FenvixHooks("sb-1", self.sock, {"Bash", "mcp__sandbox__run"}, **kw)
        return self.fx

    async def chiama(self, hook, coppia_o_dati):
        if isinstance(coppia_o_dati, tuple):
            dati, tid = coppia_o_dati
        else:
            dati, tid = coppia_o_dati, None
        r = await hook(dati, tid, {"signal": None})
        self.assertEqual(r, {})
        return r

    async def quiete(self):
        for _ in range(50):
            await asyncio.sleep(0.01)
            sp = self.fx._spinta
            if sp is None or (self.fx._fatto == self.fx._evento and not sp.is_set()):
                return
        self.fail("lavoratore non in quiete")


# ---------------- prova 1: ordine degli eventi ----------------
class Prova1Ordine(Base):
    async def test_prompt_e_strumento_subito_uniti(self):
        """Se lo strumento arriva prima che il dormi sia partito, il dormi non serve: resta solo la sveglia."""
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await self.chiama(fx.prima_strumento, pre("t1"))
        self.assertEqual(f.solo_cmd()[-1], "sveglia")

    async def test_turno_zero_strumenti(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await self.chiama(fx.su_stop, STOP)
            await self.quiete()
        self.assertEqual(set(f.solo_cmd()), {"dormi"})

    async def test_dormi_si_ripete_senza_fidarsi_dello_stato(self):
        """fenvixd riavviato o svegliato da altri: il modulo non salta il dormi perché "crede" di dormire già."""
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await self.quiete()
            await self.chiama(fx.su_stop, STOP)
            await self.quiete()
        self.assertEqual(f.solo_cmd(), ["dormi", "dormi"])

    async def test_pre_mentre_dormi_in_volo(self):
        """Il caso del revisore: un dormi lento è già partito quando arriva PreToolUse; l'hook torna solo dopo
        una sveglia successiva."""
        async with FintoFenvixd(self.sock, ritardo={"dormi": 0.2}) as f:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await asyncio.sleep(0.05)
            self.assertEqual(f.solo_cmd(), ["dormi"])
            await self.chiama(fx.prima_strumento, pre("b"))
            self.assertEqual(f.solo_cmd(), ["dormi", "sveglia"])

    async def test_pre_a_meta_giro_coperto_dalla_sveglia(self):
        """Uno strumento arrivato mentre una sveglia è in volo è coperto da quella sveglia (non aspetta un giro)."""
        async with FintoFenvixd(self.sock, ritardo={"sveglia": 0.2}) as f:
            fx = self.nuovo()
            a = asyncio.create_task(self.chiama(fx.prima_strumento, pre("a")))
            await asyncio.sleep(0.05)
            t0 = time.monotonic()
            await self.chiama(fx.prima_strumento, pre("b"))
            self.assertLess(time.monotonic() - t0, 0.3)
            await a

    async def test_turno_un_strumento(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await self.quiete()  # nella realtà qui c'è la chiamata al modello (secondi)
            await self.chiama(fx.prima_strumento, pre("t1"))
            self.assertEqual(f.solo_cmd()[-1], "sveglia")  # PreToolUse aspetta la sveglia
            await self.chiama(fx.dopo_strumento, post("t1"))
            await self.chiama(fx.su_stop, STOP)
            await self.quiete()
        self.assertEqual(f.solo_cmd(), ["dormi", "sveglia", "dormi"])

    async def test_tre_strumenti_in_fila_e_fallito(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await self.quiete()
            for t in ("a", "b"):
                await self.chiama(fx.prima_strumento, pre(t))
                await self.chiama(fx.dopo_strumento, post(t))
            await self.chiama(fx.prima_strumento, pre("c"))
            await self.chiama(fx.dopo_strumento, fallito("c"))
            await self.chiama(fx.su_stop, STOP)
            await self.quiete()
        c = f.solo_cmd()
        self.assertEqual(c[0], "dormi")
        self.assertEqual(c[-1], "dormi")
        self.assertEqual(c.count("sveglia"), 3)
        self.assertEqual(fx._in_corso, {})

    async def test_due_in_parallelo(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await asyncio.gather(self.chiama(fx.prima_strumento, pre("a")),
                                 self.chiama(fx.prima_strumento, pre("b")))
            await self.chiama(fx.dopo_strumento, post("a"))
            await self.quiete()
            self.assertNotEqual(f.solo_cmd()[-1], "dormi", "dormi mentre b lavora")
            await self.chiama(fx.dopo_strumento, post("b"))
            await self.quiete()
        self.assertEqual(f.solo_cmd()[-1], "dormi")

    async def test_ordine_post_poi_pre_concorrenti(self):
        """PostToolUse(a) e PreToolUse(b) nello stesso giro del lavoratore: deve restare la sveglia."""
        for _ in range(20):
            async with FintoFenvixd(self.sock, ritardo={"dormi": 0.02}) as f:
                fx = self.nuovo(t_dormi=0.5)
                await self.chiama(fx.prima_strumento, pre("a"))
                await asyncio.gather(self.chiama(fx.dopo_strumento, post("a")),
                                     self.chiama(fx.prima_strumento, pre("b")))
                await self.quiete()
                self.assertEqual(f.solo_cmd()[-1], "sveglia")
                self.assertEqual(fx._stato, "sveglia")
                await fx.chiudi()

    async def test_sotto_agenti_intrecciati_e_stop(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.prima_strumento, pre("s1", agent_id="A1", agent_type="g"))
            await self.chiama(fx.prima_strumento, pre("s2", agent_id="A2", agent_type="g"))
            await self.chiama(fx.prima_strumento, pre("m1"))
            await self.chiama(fx.dopo_strumento, post("s1", agent_id="A1", agent_type="g"))
            await self.chiama(fx.su_stop, STOP)                # toglie solo m1
            self.assertEqual(set(fx._in_corso), {"s2"})
            await self.quiete()
            self.assertEqual(f.solo_cmd()[-1], "sveglia")
            await self.chiama(fx.su_stop_sotto_agente, stop_sotto("A2"))  # sotto-agente interrotto
            await self.quiete()
            self.assertEqual(fx._in_corso, {})
            self.assertEqual(f.solo_cmd()[-1], "dormi")

    async def test_post_tardivo_dopo_stop(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            await self.chiama(fx.prima_strumento, pre("a"))
            await self.chiama(fx.su_stop, STOP)
            await self.quiete()
            n = len(f.comandi)
            await self.chiama(fx.dopo_strumento, post("a"))   # non fa niente
            await self.quiete()
            self.assertEqual(len(f.comandi), n)
            self.assertEqual(fx._in_corso, {})

    async def test_strumenti_fuori_elenco(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            for nome in ("WebSearch", "Task", "BashOutput", "mcp__altro__x"):
                await self.chiama(fx.prima_strumento, pre("x" + nome, nome=nome))
            await self.quiete()
            self.assertEqual(f.comandi, [])
            await self.chiama(fx.prima_strumento, pre("m", nome="mcp__sandbox__run"))
            self.assertEqual(f.solo_cmd(), ["sveglia"])

    async def test_nome_mcp_con_trattino(self):
        async with FintoFenvixd(self.sock) as f:
            self.fx = FenvixHooks("sb-1", self.sock, {"mcp__mio-server__run"})
            self.assertEqual(self.fx.hooks()["PreToolUse"][0].matcher, "mcp__mio-server__run")
            await self.chiama(self.fx.prima_strumento, pre("m", nome="mcp__mio-server__run"))
            self.assertEqual(f.solo_cmd(), ["sveglia"])

    def test_nome_sandbox_e_strumenti_non_validi(self):
        for nome in ("a b", "a\nsveglia x", "", "x" * 200, None, "a/b"):
            with self.assertRaises(ValueError):
                FenvixHooks(nome, "/x", {"Bash"})
        with self.assertRaises(ValueError):
            FenvixHooks("ok", "/x", set())
        with self.assertRaises(ValueError):
            FenvixHooks("ok", "/x", {"Bash|.*"})

    def test_hooks_per_sdk(self):
        h = FenvixHooks("ok", "/x", {"Bash", "mcp__sandbox__run"}).hooks()
        self.assertEqual(set(h), {"UserPromptSubmit", "PreToolUse", "PostToolUse", "PostToolUseFailure",
                                  "Stop", "SubagentStop"})
        for v in h.values():
            self.assertIsInstance(v[0], HookMatcher)
            self.assertIsNone(v[0].on_failure)
        self.assertEqual(h["PreToolUse"][0].matcher, "Bash|mcp__sandbox__run")

    async def test_solo_comando_e_nome_escono(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            d, t = pre("a")
            d["tool_input"] = {"command": "SEGRETO"}
            await self.chiama(fx.prima_strumento, (d, t))
        for c in f.comandi:
            self.assertEqual(len(c), 2)
            self.assertIn(c[0], ("dormi", "sveglia"))
            self.assertEqual(c[1], "sb-1")


class Prova1bSottofondo(Base):
    async def test_comando_in_sottofondo_tiene_sveglia(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            d, t = pre("a")
            d["tool_input"] = {"command": "npm run dev", "run_in_background": True}
            await self.chiama(fx.prima_strumento, (d, t))
            p, _ = post("a")
            p["tool_input"] = d["tool_input"]
            await self.chiama(fx.dopo_strumento, (p, t))
            await self.quiete()
            self.assertNotIn("dormi", f.solo_cmd())
            # Stop senza elenco: prudenza, resta sveglia
            await self.chiama(fx.su_stop, STOP)
            await self.quiete()
            self.assertNotIn("dormi", f.solo_cmd())
            # Stop con la shell ancora in sottofondo: resta sveglia
            s1 = dict(STOP, background_tasks=[{"id": "1", "type": "shell", "status": "running", "description": "x"}])
            await self.chiama(fx.su_stop, s1)
            await self.quiete()
            self.assertNotIn("dormi", f.solo_cmd())
            # solo sotto-agenti in sottofondo (i loro strumenti si contano a parte): si dorme
            s2 = dict(STOP, background_tasks=[{"id": "2", "type": "subagent", "status": "running", "description": "y"}])
            await self.chiama(fx.su_stop, s2)
            await self.quiete()
            self.assertEqual(f.solo_cmd()[-1], "dormi")


    async def test_sottofondo_e_sotto_agenti_e_tipi(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            d, t = pre("a")
            d["tool_input"] = {"command": "npm run dev", "run_in_background": True}
            await self.chiama(fx.prima_strumento, (d, t))
            p, _ = post("a")
            p["tool_input"] = d["tool_input"]
            await self.chiama(fx.dopo_strumento, (p, t))
            shell = [{"id": "1", "type": "shell", "status": "running", "description": "x"}]
            await self.chiama(fx.su_stop_sotto_agente, dict(stop_sotto("A1"), background_tasks=shell))
            await self.chiama(fx.su_stop_sotto_agente, stop_sotto("A1"))   # senza elenco
            monitor = [{"id": "3", "type": "monitor", "status": "running", "description": "m"}]
            await self.chiama(fx.su_stop, dict(STOP, background_tasks=monitor))
            await self.quiete()
            self.assertNotIn("dormi", f.solo_cmd())
            await self.chiama(fx.su_stop, dict(STOP, background_tasks=[]))
            await self.quiete()
            self.assertEqual(f.solo_cmd()[-1], "dormi")

    async def test_sottofondo_tardivo_e_strumento_estraneo(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            p, t = post("w", nome="WebFetch")
            p["tool_input"] = {"run_in_background": True}
            await self.chiama(fx.dopo_strumento, (p, t))
            self.assertFalse(fx._sottofondo)
            await self.chiama(fx.prima_strumento, pre("a"))
            await self.chiama(fx.su_stop, dict(STOP, background_tasks=[]))
            await self.quiete()
            p, t = post("a")
            p["tool_input"] = {"run_in_background": True}
            await self.chiama(fx.dopo_strumento, (p, t))     # PostToolUse dopo lo Stop, comando in sottofondo
            await self.quiete()
            self.assertEqual(f.solo_cmd()[-1], "sveglia")


class Prova1cRobustezza(Base):
    async def test_strumenti_senza_id(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            for _ in range(2):
                d, _t = pre("x")
                del d["tool_use_id"]
                await self.chiama(fx.prima_strumento, (d, None))
            d, _t = post("x")
            del d["tool_use_id"]
            await self.chiama(fx.dopo_strumento, (d, None))
            await self.quiete()
            self.assertEqual(len(fx._in_corso), 2)
            self.assertNotIn("dormi", f.solo_cmd())

    async def test_chiudi_lascia_partire_l_ultimo_dormi(self):
        async with FintoFenvixd(self.sock, ritardo={"dormi": 0.1}) as f:
            fx = self.nuovo()
            await self.chiama(fx.prima_strumento, pre("a"))
            await self.chiama(fx.dopo_strumento, post("a"))
            await self.chiama(fx.su_stop, STOP)
            await fx.chiudi()
            self.assertEqual(f.solo_cmd()[-1], "dormi")

    async def test_input_storti_non_sollevano(self):
        async with FintoFenvixd(self.sock):
            fx = self.nuovo()
            for hook in (fx.su_prompt, fx.prima_strumento, fx.dopo_strumento, fx.su_stop, fx.su_stop_sotto_agente):
                for dati in ({}, None, {"tool_name": "Bash", "tool_input": None}):
                    self.assertEqual(await hook(dati, None, {"signal": None}), {})

    async def test_lavoratore_sopravvive_a_un_errore(self):
        async with FintoFenvixd(self.sock) as f:
            fx = self.nuovo()
            vero = fx._manda
            n = {"volte": 0}

            async def rotto(*a):
                n["volte"] += 1
                if n["volte"] == 1:
                    raise RuntimeError("guasto")
                return await vero(*a)
            fx._manda = rotto
            with self.assertLogs("fenvix_hooks", "WARNING"):
                await self.chiama(fx.su_prompt, PROMPT)
                await self.quiete()
            self.assertEqual(fx._stato, "sconosciuto")
            await self.chiama(fx.prima_strumento, pre("a"))
            self.assertEqual(f.solo_cmd(), ["sveglia"])
            self.assertFalse(fx._lavoratore.done())

    async def test_chiudi_libera_chi_aspetta(self):
        async with FintoFenvixd(self.sock, muto=True):
            fx = self.nuovo(t_dormi=0.05)  # chiudi aspetta al massimo t_dormi + 0,5 s
            compito = asyncio.create_task(self.chiama(fx.prima_strumento, pre("a")))
            await asyncio.sleep(0.05)
            t0 = time.monotonic()
            await fx.chiudi()
            await compito
            self.assertLess(time.monotonic() - t0, 0.8)


class Prova1dDueCicli(unittest.TestCase):
    def test_stesso_oggetto_in_due_asyncio_run(self):
        """Uso comune dell'SDK: un asyncio.run per ogni domanda, stesse opzioni (stessi hook)."""
        d = tempfile.mkdtemp()
        sock = os.path.join(d, "f.sock")
        fx = FenvixHooks("sb-1", sock, {"Bash"})
        comandi = []

        async def giro():
            async def gest(r, w):
                comandi.append((await r.readline()).decode().split()[0])
                w.write(b"null\n")
                await w.drain()
                w.close()
            srv = await asyncio.start_unix_server(gest, sock)
            try:
                await fx.prima_strumento(*pre("a"), {})
                await fx.dopo_strumento(*post("a"), {})
                await asyncio.sleep(0.1)
                lav = fx._lavoratore
                return lav.done(), fx.errori
            finally:
                srv.close()
        self.assertEqual(asyncio.run(giro()), (False, 0))
        self.assertEqual(asyncio.run(giro()), (False, 0))
        self.assertEqual(comandi, ["sveglia", "dormi", "sveglia", "dormi"])


# ---------------- prova 2: fenvixd assente, lento, annullamento ----------------
class Prova2Guasti(Base):
    async def test_socket_assente(self):
        fx = self.nuovo()
        t0 = time.monotonic()
        with self.assertLogs("fenvix_hooks", "WARNING"):
            await self.chiama(fx.prima_strumento, pre("a"))
            await self.chiama(fx.dopo_strumento, post("a"))
            await self.chiama(fx.su_stop, STOP)
        self.assertLess(time.monotonic() - t0, 1.0)
        self.assertEqual(fx._stato, "sconosciuto")

    async def test_fenvixd_muto_con_parallelo(self):
        async with FintoFenvixd(self.sock, muto=True) as f:
            fx = self.nuovo(t_dormi=0.05, t_sveglia=0.1, t_riprova=0.2, t_attesa=2.0)
            t0 = time.monotonic()
            with self.assertLogs("fenvix_hooks", "WARNING"):
                await asyncio.gather(*[self.chiama(fx.prima_strumento, pre(f"t{i}")) for i in range(9)])
            dur = time.monotonic() - t0
            self.assertLess(dur, 1.0, "le sveglie in parallelo devono essere unite, non in fila")
            # al massimo un paio di giri del lavoratore (2 tentativi ciascuno), non 9
            self.assertLessEqual(f.solo_cmd().count("sveglia"), 4)

    async def test_attesa_scaduta_ritorna_vuoto(self):
        async with FintoFenvixd(self.sock, muto=True):
            fx = self.nuovo(t_sveglia=0.5, t_riprova=0.5, t_attesa=0.1)
            t0 = time.monotonic()
            with self.assertLogs("fenvix_hooks", "WARNING") as l:
                await self.chiama(fx.prima_strumento, pre("a"))
            self.assertLess(time.monotonic() - t0, 0.3)
            self.assertTrue(any("TimeoutError" in m for m in l.output))

    async def test_sandbox_sconosciuta_risposta_vuota(self):
        async def vuoto(r, w):
            await r.readline()
            w.close()
        srv = await asyncio.start_unix_server(vuoto, self.sock)
        try:
            fx = self.nuovo()
            with self.assertLogs("fenvix_hooks", "WARNING") as l:
                await self.chiama(fx.prima_strumento, pre("a"))
            self.assertTrue(any("JSONDecodeError" in m for m in l.output))
        finally:
            srv.close()

    async def test_annullamento_non_perde_la_sveglia(self):
        async with FintoFenvixd(self.sock, ritardo={"sveglia": 0.2}) as f:
            fx = self.nuovo()
            d, t = pre("a")
            compito = asyncio.create_task(fx.prima_strumento(d, t, {"signal": None}))
            await asyncio.sleep(0.05)
            compito.cancel()
            with self.assertRaises(asyncio.CancelledError):
                await compito
            await asyncio.sleep(0.3)
            self.assertEqual(f.solo_cmd(), ["sveglia"])
            self.assertEqual(fx._stato, "sveglia")

    async def test_sveglia_riprova_una_volta(self):
        tentativi = []

        async def prima_muto(r, w):
            tentativi.append(await r.readline())
            if len(tentativi) == 1:
                await asyncio.sleep(1)
            w.write(b"null\n")
            await w.drain()
            w.close()
        srv = await asyncio.start_unix_server(prima_muto, self.sock)
        try:
            fx = self.nuovo(t_sveglia=0.1, t_riprova=0.5)
            with self.assertLogs("fenvix_hooks", "WARNING"):
                await self.chiama(fx.prima_strumento, pre("a"))
            self.assertEqual(len(tentativi), 2)
            self.assertEqual(fx._stato, "sveglia")
        finally:
            srv.close()


# ---------------- prova 3 e 4: con il prototipo vero ----------------
def avvia_fenvixd(modo, sock, utente=None):
    # fenvixd.py usa numpy, che non è nel venv dell'SDK: si usa il python di sistema
    cmd = ["/usr/bin/python3", "-I", FENVIXD, modo, sock]
    if utente:
        # setpriv esegue fenvixd con lo stesso pid (runuser lascia un figlio vivo dopo kill)
        cmd = ["setpriv", "--reuid=nobody", "--regid=nogroup", "--clear-groups"] + cmd
    p = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    for _ in range(200):
        if os.path.exists(sock):
            return p
        time.sleep(0.01)
    p.kill()
    raise RuntimeError("fenvixd non partito: " + p.stderr.read().decode()[-500:])


def ferma(p):
    p.kill()
    p.wait()
    err = p.stderr.read().decode()
    p.stderr.close()
    return err


class Prova3Prototipo(Base):
    async def test_modo_nulla_turno(self):
        p = avvia_fenvixd("nulla", self.sock)
        try:
            fx = self.nuovo()
            await self.chiama(fx.su_prompt, PROMPT)
            await self.chiama(fx.prima_strumento, pre("a"))
            await self.chiama(fx.dopo_strumento, post("a"))
            await self.chiama(fx.su_stop, STOP)
            await self.quiete()
            self.assertEqual(fx.errori, 0)
            self.assertEqual(fx._stato, "dorme")
        finally:
            ferma(p)

    async def test_modo_S_sandbox_sconosciuta(self):
        """Il nome non è registrato: in fenvixd.py, Fenvixd.dormi/sveglia, `self.sb[nome]` lancia KeyError prima di
        toccare i cgroup (questo si legge nel codice; la prova controlla il KeyError e la risposta dell'hook)."""
        os.chmod(self.dir, 0o777)
        utente = "nobody" if os.geteuid() == 0 else None
        p = avvia_fenvixd("S", self.sock, utente)
        try:
            fx = self.nuovo()
            with self.assertLogs("fenvix_hooks", "WARNING") as l:
                await self.chiama(fx.prima_strumento, pre("a"))
                await self.chiama(fx.dopo_strumento, post("a"))
                await self.quiete()
            self.assertTrue(any("JSONDecodeError" in m for m in l.output))
            self.assertEqual(fx._stato, "sconosciuto")
        finally:
            err = ferma(p)
        self.assertIn("KeyError", err)


class Prova4Costo(Base):
    async def test_latenza(self):
        p = avvia_fenvixd("nulla", self.sock)
        try:
            fx = self.nuovo()
            tempi = []
            for i in range(300):
                t0 = time.perf_counter()
                await fx._manda("sveglia" if i % 2 else "dormi", 2.0)
                tempi.append((time.perf_counter() - t0) * 1000)
            tempi.sort()
            media, p99 = statistics.mean(tempi), tempi[math.ceil(len(tempi) * 0.99) - 1]
            risultato = dict(chiamate=len(tempi), media_ms=round(media, 3), p99_ms=round(p99, 3),
                             max_ms=round(tempi[-1], 3))
            if os.environ.get("FENVIX_SALVA_LATENZA"):
                with open(os.path.join(QUI, "latenza.json"), "w") as fh:
                    json.dump(risultato, fh)
            print("\nlatenza:", risultato)
            self.assertEqual(fx.errori, 0)
            self.assertLess(p99, 50)
        finally:
            ferma(p)


if __name__ == "__main__":
    logging.basicConfig(level=logging.WARNING)
    unittest.main()
