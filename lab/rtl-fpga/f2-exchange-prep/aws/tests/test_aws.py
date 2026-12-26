"""Tests of the AWS commands with a fake AWS (fake_aws.py behind the real CLI): no network, no account, no cost.
  FNX_AWSCLI=<venv with awscli==1.46.3> AWS_FPGA=<clone of aws-fpga, branch f2> python3 test_aws.py [name...] [--sweep]
Without --sweep: about 3 minutes with 4 processes. --sweep: every AWS call of every command fails once, before and after doing its work; then the
same command is run again and must arrive at the same end, with nothing extra left in the account."""
import concurrent.futures
import glob
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tarfile
import tempfile
import time

HERE = os.path.dirname(os.path.realpath(__file__))
AWS = os.path.dirname(HERE)
ROOT = os.path.abspath(os.path.join(HERE, *[".."] * 5))
KIT = os.environ["AWS_FPGA"]
SHA = "a" * 40
PAYLOAD = "lab/rtl-fpga/f2-exchange-prep/aws/tests/fake_payload.sh"


class World:
    def __init__(self):
        self.dir = tempfile.mkdtemp(prefix="fnx-aws-")
        self.aws = os.path.join(self.dir, "aws")
        self.home = os.path.join(self.dir, "home")
        os.makedirs(self.aws), os.makedirs(self.home)
        self.env = {"PATH": f"{HERE}/bin:{os.environ['PATH']}", "HOME": self.home, "FNX_AWSCLI": os.environ["FNX_AWSCLI"], "FAKE_AWS": self.aws, "FAKE_SHA": SHA,
                    "FNX_SHA": SHA, "FNX_WAIT_S": "0", "LANG": "C.UTF-8"}

    def copy(self):
        """Another account in the same state."""
        v = World()
        shutil.copytree(self.aws, v.aws, dirs_exist_ok=True), shutil.copytree(self.home, v.home, dirs_exist_ok=True)
        return v

    def processes(self):
        """What the commands of this test have left running: {pid: command}. Other tests may be going on the same machine."""
        out = {}
        for p in glob.glob("/proc/[0-9]*"):
            try:
                if os.fsencode(self.dir) in open(p + "/environ", "rb").read():
                    out[int(p[6:])] = open(p + "/cmdline", "rb").read().replace(b"\0", b" ").decode(errors="replace")
            except OSError:                                                     # gone, or not ours
                pass
        return out

    def end(self):
        for p in self.processes():
            try:
                os.kill(p, signal.SIGKILL)
            except ProcessLookupError:
                pass
        shutil.rmtree(self.dir, ignore_errors=True)

    def run(self, script, *args, ok=None, says="", stdin=True, **env):
        """The way Mirco runs it: the script arrives on the standard input."""
        with open(os.path.join(AWS, script)) as f:
            p = subprocess.run(["bash", "-s", *args], stdin=f, capture_output=True, text=True, env={**self.env, **env}, timeout=300)
        self.out = p.stdout + p.stderr
        assert ok is None or (p.returncode == 0) == ok, f"{script} {args}: exit code {p.returncode}\n{self.out}"
        assert says in self.out, f"{script} {args}: '{says}' missing in\n{self.out}"
        assert "command not found" not in self.out and "syntax error" not in self.out and "unbound" not in self.out, self.out
        assert "TestFailed" not in self.out and "Unknown options" not in self.out, self.out
        return p.returncode

    def objects_run(self):
        """The name of the only run in the bucket."""
        return next(k.split("/")[1] for k in self.objects() if k.startswith("results/"))

    def state(self, change=None):
        path = os.path.join(self.aws, "state.json")
        s = json.load(open(path)) if os.path.exists(path) else {}
        if change:
            change(s)
            json.dump(s, open(path, "w"))
        return s

    def left(self):
        """Everything that exists in the account, except what is free and declared: the service role."""
        s = self.state()
        return sorted([f"bucket {b}" for b in s["buckets"]] + [f"role {r}" for r in s["roles"]] + [f"profile {p}" for p in s["profiles"]] +
                      [f"machine {i}" for i, m in s["machines"].items() if m["state"] != "terminated"] + [f"volume {v}" for v in s["volumes"]] +
                      [f"alarm {a}" for a in s["alarms"]] + [f"image {i}" for i in s["images"]])

    def objects(self):
        return sorted(k for b in self.state()["buckets"].values() for k in b["objects"])

    def bucket(self):
        return next(iter(self.state()["buckets"]))

    def console(self, text):
        with open(os.path.join(self.aws, "console"), "w") as f:
            f.write(text)

    def create(self):
        self.run("storage.sh", "create", ok=True, FNX_SI="si")

    def build(self, encrypt=True, violated=False, tag="fnx"):
        """A finished build: the real script of the kit, with a fake Vivado."""
        cl = os.path.join(self.dir, "kit", "cl_test")
        shutil.rmtree(cl, ignore_errors=True)
        os.makedirs(cl + "/design"), os.makedirs(cl + "/build/checkpoints"), os.makedirs(cl + "/build/scripts")
        for name in ("cl_id_defines.vh", "cl_test.sv", "small.svh"):
            with open(f"{cl}/design/{name}", "w") as f:
                f.write("`define CL_SH_ID0 32'hF000_1D0F\n`define CL_SH_ID1 32'h1D51_FEDD\n")
        b = os.path.join(self.dir, "vivado")
        os.makedirs(b, exist_ok=True)
        shutil.copy(HERE + "/fake_vivado.sh", b + "/vivado")
        scripts = KIT + "/hdk/common/shell_stable/build/scripts"
        env = {**os.environ, "PATH": f"{b}:{os.environ['PATH']}", "CL_DIR": cl, "HDK_SHELL_DIR": KIT + "/hdk/common/shell_stable", "AWS_FPGA_REPO_DIR": KIT,
               "FAKE_VIOLATED": "1" if violated else ""}
        p = subprocess.run([sys.executable, "-I", scripts + "/aws_build_dcp_from_cl.py", "-c", "cl_test", "-m", "xdma_shell", "-t", tag] + ([] if encrypt else ["--no-encrypt"]),
                           cwd=cl + "/build/scripts", env=env, capture_output=True, text=True)
        assert os.path.exists(f"{cl}/build/checkpoints/{tag}.Developer_CL.tar"), p.stdout + p.stderr
        return cl

    def save(self, *args, ok=True, **env):
        """save_dcp.sh as the machine runs it, with the permissions of the role."""
        p = subprocess.run(["bash", AWS + "/save_dcp.sh", *args], capture_output=True, text=True, env={**self.env, "FAKE_AS": "machine", **env}, timeout=100)
        self.out = p.stdout + p.stderr
        assert (p.returncode == 0) == ok, self.out
        assert "TestFailed" not in self.out, self.out


def test_whole_life(w):
    """The way from nothing to the image and back to nothing."""
    w.run("storage.sh", "create", ok=False, says="FNX_SI=si")
    assert not w.state(), "it touched AWS without the yes"
    w.create()
    b = w.state()["buckets"][w.bucket()]
    assert b["private"] and b["tags"] == {"fnx-prova": "f2-exchange"} and b["rules"] == [["dcp/", 30]], b
    before = w.left()
    w.create()                                                                 # again: nothing more
    assert w.left() == before and len(before) == 3, w.left()
    cl = w.build()
    w.save("check", w.bucket())
    w.save("save", w.bucket(), cl, "fnx")
    assert "timing=met|encrypted=yes (0 sorgenti in chiaro su 2)" in w.out, w.out
    assert all(o["checked"] for o in w.state()["buckets"][w.bucket()]["objects"].values())
    w.run("storage.sh", "delete", ok=False, says="non è ancora diventata")
    assert w.left() == before, "a synthesis was thrown away"
    w.state(lambda s: s.update(image_polls=40))
    w.run("make_afi.sh", ok=True, says="NON ANCORA PRONTA")
    w.run("storage.sh", "delete", ok=False, says="sta ancora preparando")
    image = next(iter(w.state()["images"]))
    w.run("delete_afi.sh", ok=False, says="ancora in preparazione", FNX_AFI=image)
    w.run("make_afi.sh", ok=True, says="IMMAGINE PRONTA")
    assert w.state()["images"][image]["global"] in w.out and len(w.state()["images"]) == 1
    w.run("make_afi.sh", ok=True, says="già chiesta")
    assert len(w.state()["images"]) == 1
    w.run("storage.sh", "delete", ok=True, says="CANCELLATO TUTTO")
    assert w.left() == [f"image {image}"], w.left()
    w.run("storage.sh", "delete", ok=True)                                      # nothing left to delete: no error
    w.run("delete_afi.sh", ok=False, says=image)
    w.run("delete_afi.sh", ok=True, says="NON ESISTE", FNX_AFI="afi-0123456789abcdef0")
    w.state(lambda s: s["images"].update({"afi-0aaaaaaaaaaaaaaaa": {**s["images"][image], "id": "afi-0aaaaaaaaaaaaaaaa", "tags": {}}}))
    w.run("delete_afi.sh", ok=False, says="non è fra le nostre", FNX_AFI="afi-0aaaaaaaaaaaaaaaa")
    w.state(lambda s: s["images"].pop("afi-0aaaaaaaaaaaaaaaa"))
    w.run("delete_afi.sh", ok=True, says="Immagini nostre rimaste: 0", FNX_AFI=image)
    assert w.left() == []


def test_role_is_narrow(w):
    """The machine can only write, only under dcp/ and results/."""
    w.create()
    for args in (["s3api", "list-buckets"], ["s3api", "get-object", "--bucket", w.bucket(), "--key", "dcp/x", "/dev/null"], ["s3api", "put-object", "--bucket", w.bucket(), "--key", "other"],
                 ["ec2", "describe-instances"], ["s3api", "delete-bucket", "--bucket", w.bucket()]):
        p = subprocess.run([HERE + "/bin/aws", *args, "--region", "us-east-1"], env={**w.env, "FAKE_AS": "machine"}, capture_output=True, text=True)
        assert "AccessDenied" in p.stderr, (args, p.stderr)


def test_save_dcp_refuses(w):
    w.create()
    b = w.bucket()
    cl = w.build(encrypt=False)
    w.save("save", b, cl, "fnx")
    assert "encrypted=no (2 sorgenti in chiaro su 2)" in w.out and "sorgenti non cifrati" in w.out, w.out
    w.run("make_afi.sh", ok=False, says="cifrata=no")
    assert not w.state()["images"]
    w.run("make_afi.sh", ok=True, says="IMMAGINE PRONTA", FNX_FORZA="si")
    cl = w.build(violated=True, tag="late")
    w.save("save", b, cl, "late")
    assert "timing=violated" in w.out
    w.run("make_afi.sh", ok=False, says="ci sono più sintesi")
    key = next(k for k in w.objects() if "late" in k and k.endswith(".tar"))
    w.run("make_afi.sh", ok=False, says="tempi=violated", FNX_DCP=key)
    w.run("make_afi.sh", ok=False, says="non c'è nel deposito", FNX_DCP="dcp/nothing.tar")
    n = len(w.objects())
    w.save("save", b, cl, "missing", ok=False)
    assert "non è arrivata in fondo" in w.out
    # a package whose checkpoint is not the one of its manifest
    path = cl + "/build/checkpoints/late.Developer_CL.tar"
    with tempfile.TemporaryDirectory() as t:
        with tarfile.open(path) as f:
            f.extractall(t, filter="data")
        with open(t + "/to_aws/late.SH_CL_routed.dcp", "ab") as f:
            f.write(b"x")
        subprocess.run(["tar", "-cf", path, "./to_aws"], cwd=t, check=True)
    w.save("save", b, cl, "late", ok=False)
    assert "non ha l'impronta del manifesto" in w.out
    with open(path, "wb") as f:
        f.write(b"not a tar")
    w.save("save", b, cl, "late", ok=False)
    w.save("save", b, cl, ok=False)
    assert len(w.objects()) == n


def test_save_dcp_retries(w):
    w.create()
    b, cl = w.bucket(), w.build()
    n = lambda: w.state()["calls"].get("PutObject", 0)
    w.save("save", b, cl, "fnx", FAKE_FAIL="PutObject:1:SlowDown,PutObject:2:SlowDown")
    assert "dcp_salvato" in w.out and n() == 4, w.out
    w.save("save", b, cl, "fnx", ok=False, FAKE_FAIL="PutObject:*:SlowDown")
    assert "NON salvato" in w.out
    w.save("check", "fnx-afi-000000000000", ok=False)                           # no such bucket
    w.save("check", b, ok=False, FNX_SAVE_MAX_S="1", FAKE_FAIL="PutObject:*:SlowDown", FNX_WAIT_S="1")
    # an upload stopped before its .info: not a synthesis for make_afi.sh
    w.state(lambda s: s["buckets"][b]["objects"].pop(next(k for k in s["buckets"][b]["objects"] if k.endswith(".info"))))
    w.run("make_afi.sh", ok=False, says="il salvataggio non è finito")


def test_afi_fails(w):
    w.create()
    w.save("save", w.bucket(), w.build(), "fnx")
    w.state(lambda s: s.update(image_result="failed"))
    w.run("make_afi.sh", ok=False, says="AWS NON HA FATTO L'IMMAGINE")
    assert "UNKNOWN_BITSTREAM" in w.out and "log scaricati" in w.out
    assert glob.glob(w.home + "/fnx-afi-afi-*/State"), w.out
    w.run("make_afi.sh", ok=False, says="FNX_RIPROVA=si")
    assert len(w.state()["images"]) == 1
    w.state(lambda s: s.update(image_result="available"))
    w.run("make_afi.sh", ok=True, says="IMMAGINE PRONTA", FNX_RIPROVA="si")      # a new token: AWS really tries again
    assert len(w.state()["images"]) == 2
    w.run("storage.sh", "delete", ok=True)
    assert len(w.left()) == 2


def test_afi_again(w):
    """A new attempt is a new one, whatever images have been deleted in between."""
    w.create()
    w.save("save", w.bucket(), w.build(), "fnx")
    w.state(lambda s: s.update(image_result="failed"))
    w.run("make_afi.sh", ok=False)
    w.run("make_afi.sh", ok=False, FNX_RIPROVA="si")
    first, second = sorted(w.state()["images"])
    w.run("delete_afi.sh", ok=True, says="Immagini nostre rimaste: 1", FNX_AFI=first)
    w.state(lambda s: s.update(image_result="available"))
    w.run("make_afi.sh", ok=True, says="IMMAGINE PRONTA", FNX_RIPROVA="si")
    for image in sorted(w.state()["images"]):
        w.run("delete_afi.sh", ok=True, FNX_AFI=image)
    w.run("make_afi.sh", ok=False, says="non esiste più")                        # the token of the first attempt: AWS may give back the image that was deleted
    w.run("make_afi.sh", ok=True, says="IMMAGINE PRONTA", FNX_RIPROVA="si")
    w.run("delete_afi.sh", ok=True, FNX_AFI=max(w.state()["images"]))
    w.run("make_afi.sh", ok=False, says="Rilancia lo stesso comando dopo le", FNX_RIPROVA="si")      # deleted within the hour: AWS gives back that one


def test_not_ours(w):
    """A role with our name made by somebody else, two buckets, a machine that is using the role."""
    w.create()
    w.state(lambda s: s["roles"]["fnx-afi-writer"].update(tags={}))
    w.run("storage.sh", "create", ok=False, says="non è di questi comandi", FNX_SI="si")
    w.run("storage.sh", "delete", ok=False, says="non è di questi comandi")
    w.state(lambda s: s["roles"]["fnx-afi-writer"].update(tags={"fnx-prova": "f2-exchange"}))
    w.state(lambda s: s["buckets"].update({"fnx-afi-aaaaaaaaaaaa": {"objects": {}, "private": True, "tags": {}, "rules": []}, "fnx-afi-of-somebody": {"objects": {}}}))
    w.run("storage.sh", "delete", ok=False, says="più di un deposito")
    w.run("storage.sh", "delete", ok=False, says="non è di questi comandi", FNX_BUCKET="fnx-afi-of-somebody")
    w.run("storage.sh", "delete", FNX_BUCKET="fnx-afi-aaaaaaaaaaaa")
    assert "bucket fnx-afi-aaaaaaaaaaaa" not in w.left() and "bucket fnx-afi-of-somebody" in w.left()
    # the same shape of name, somebody else's: it has another tag, or no tag and something in it
    for b, t in (("fnx-afi-produzione01", {"owner": "another project"}), ("fnx-afi-produzione02", {}), ("fnx-afi-produzione03", {"fnx-prova": "something else"})):
        w.state(lambda s: s["buckets"].update({b: {"objects": {"customers.csv": {"size": 1}}, "private": True, "tags": t, "rules": []}}))
    w.run("storage.sh", "delete", ok=True)
    w.run("storage.sh", "delete", ok=False, says="non è di questi comandi", FNX_BUCKET="fnx-afi-produzione01")
    assert sum("produzione" in x for x in w.left()) == 3 and len(w.left()) == 4, w.left()
    w.state(lambda s: s["profiles"].update({"fnx-afi-writer": {"roles": [], "tags": {}}}))
    for args in ("delete", "create"):
        w.run("storage.sh", args, ok=False, says="un profilo fnx-afi-writer che non è di questi comandi", FNX_SI="si")
    assert "profile fnx-afi-writer" in w.left()
    w2 = World()
    w2.create()
    w2.state(lambda s: s["machines"].update({"i-0000000000000000a": {"state": "running", "launch": time.time(), "tags": {}, "profile": "fnx-afi-writer", "token": "", "id": "i-0000000000000000a"}}))
    w2.run("storage.sh", "delete", ok=False, says="esiste ancora")


# ---------------------------------------------------------------- the long run
def launch(w, ok=True, says="", **env):
    return w.run("launch.sh", ok=ok, says=says, **{"FNX_PAYLOAD": PAYLOAD, "FNX_SPENDO": "si", "FNX_AGFI": "agfi-0123456789abcdef0", **env})


def machine(w):
    return next(m for m in w.state()["machines"].values() if m["state"] != "terminated")


def test_launch_and_collect(w):
    launch(w, ok=False, says="FNX_SPENDO=si", FNX_SPENDO="")
    assert "50.84 EUR" in w.out and not w.state()
    launch(w, ok=False, says="nessun deposito")
    w.create()
    w.console("[    1.0] boot\r\nFNX|START|now\r\n")
    launch(w, says="CORSA PARTITA")
    s = w.state()
    m = machine(w)
    assert "us-east-1a: nessun posto" in w.out and "us-east-1b: accesa" in w.out
    assert list(s["alarms"].values()) == [{"machine": m["id"], "minutes": 1330}] and list(s["alarms"]) == ["fnx-f2x-" + m["id"]], s["alarms"]
    assert m["profile"] == "fnx-afi-writer" and len(s["volumes"]) == 1
    launch(w, ok=False, says="c'è già una nostra macchina")
    assert sum(m["state"] != "terminated" for m in w.state()["machines"].values()) == 1
    w.run("collect.sh", ok=True, says="Non ancora finita")
    assert machine(w) and len(w.state()["alarms"]) == 1
    w.state(lambda s: s["alarms"].clear())                                      # launch.sh was interrupted before the alarm
    w.run("collect.sh", ok=True, says="mancava l'allarme")
    assert len(w.state()["alarms"]) == 1
    run_machine(w)                                                              # the real on_machine.sh, with the real user data
    run = m["tags"]["fnx-run"]
    assert f"results/{run}/DONE" in w.objects()
    w.run("storage.sh", "delete", ok=False, says="una macchina con il ruolo")
    w.run("collect.sh", ok=True, says='esito "ok"')
    assert "ha finito" in w.out and f"results/{run}/COLLECTED" in w.objects()
    assert [x for x in w.left() if not x.startswith(("bucket", "role", "profile"))] == [], w.left()
    with tarfile.open(f"{w.home}/fnx-f2x-{run}/results.tar.gz") as t:
        assert t.extractfile("out/progress.txt").read().decode().count("cycle") == 3
        assert t.extractfile("out/made_by_run").read() == b"agfi-0123456789abcdef0\n"
    w.run("collect.sh", ok=True, says="già scaricati")
    w.run("storage.sh", "delete", ok=True)
    assert w.left() == []


def test_results_are_not_lost(w):
    w.create()
    w.console("FNX|START|now\n")
    launch(w)
    run = machine(w)["tags"]["fnx-run"]
    run_machine(w)
    w.state(lambda s: (s["machines"][machine(w)["id"]].update(state="terminated"), s["volumes"].clear()))                       # it turned itself off
    w.run("storage.sh", "delete", ok=False, says="non sono mai stati scaricati")
    w.state(lambda s: s.update(corrupt="results.tar.gz"))
    w.run("collect.sh", ok=False, says="ROVINATI")
    w.run("storage.sh", "delete", ok=False, says="non sono mai stati scaricati")
    w.state(lambda s: s.update(corrupt=""))
    w.run("collect.sh", ok=True, says="impronta giusta")
    assert "alarm" not in " ".join(w.left()), w.left()
    # the machine died between the results and DONE: the whole results, not the hourly copy
    w.state(lambda s: [s["buckets"][w.bucket()]["objects"].pop(f"results/{run}/{k}") for k in ("DONE", "COLLECTED")])
    w.state(lambda s: s["buckets"][w.bucket()]["objects"].update({f"results/{run}/partial.tar.gz": {"size": 1}}))
    w.run("collect.sh", ok=True, says="c'è l'archivio finale")
    assert "NON sono stati salvati" not in w.out, w.out
    # only the hourly copy: better than nothing, and it says so
    w.state(lambda s: [s["buckets"][w.bucket()]["objects"].pop(f"results/{run}/{k}") for k in ("COLLECTED", "partial.tar.gz")])
    w.run("storage.sh", "delete", ok=False, says="non sono mai stati scaricati")
    shutil.copy(blob(w, f"results/{run}/results.tar.gz"), blob(w, f"results/{run}/partial.tar.gz"))
    w.state(lambda s: (s["buckets"][w.bucket()]["objects"].update({f"results/{run}/partial.tar.gz": {"size": 1}}), s["buckets"][w.bucket()]["objects"].pop(f"results/{run}/results.tar.gz")))
    w.run("collect.sh", ok=True, says="SOLO UNA COPIA PARZIALE")
    w.run("storage.sh", "delete", ok=True)
    assert w.left() == []


def blob(w, key):
    import hashlib
    return os.path.join(w.aws, "objects", hashlib.sha256(f"{w.bucket()}/{key}".encode()).hexdigest())


def test_launch_goes_wrong(w):
    w.create()
    launch(w, ok=False, says="la corsa non è partita in 15 min")                 # nothing on the console
    assert "macchina terminata" in w.out and len(w.left()) == 3, w.left()
    w.console("FNX|START|now\nFNX|END|ERRORE preparazione: code 1|salvato in x\n")
    launch(w, ok=False, says="si è fermata subito")
    w.state(lambda s: s["machines"][machine(w)["id"]].update(launch=time.time() - 1350 * 60))
    w.run("collect.sh", ok=True, says="oltre il tetto")
    assert len(w.left()) == 3
    w.console("")
    launch(w, ok=False, FAKE_FAIL="PutMetricAlarm:*:InternalError", says="allarme non creato")
    assert "macchina terminata" in w.out and len(w.left()) == 3, w.left()
    w.state(lambda s: s.update(alarm_vanishes=True))
    launch(w, ok=False, says="allarme non creato")
    assert "macchina terminata" in w.out and len(w.left()) == 3, w.left()
    w.state(lambda s: (s.update(alarm_vanishes=False), s["zones"].update({"us-east-1b": "no room"})))
    launch(w, ok=False, says="nessuna zona ha posto")
    assert len(w.left()) == 3
    # the answer of run-instances is lost: the same machine again, not a second one; lost every time, and the machine not in the lists yet
    w.state(lambda s: (s["zones"].update({"us-east-1a": "room", "us-east-1b": "room"}), s.update(blind=6)))
    n = w.state()["calls"]["RunInstances"]
    w.console("FNX|START|now\n")
    launch(w, says="CORSA PARTITA", FAKE_FAIL=f"RunInstances:{n + 2}:InternalError:after")
    assert len(w.left()) == 6, w.left()
    w.state(lambda s: (s["machines"].clear(), s["volumes"].clear(), s["alarms"].clear(), s.update(blind=2)))
    n = w.state()["calls"]["RunInstances"]
    lost = ",".join(f"RunInstances:{n + i}:InternalError:after" for i in range(2, 30))
    launch(w, says="ma la macchina c'è", FAKE_FAIL=lost)
    assert len(w.left()) == 6, w.left()
    w.state(lambda s: (s["machines"].clear(), s["volumes"].clear(), s["alarms"].clear(), s.update(blind=6)))
    n = w.state()["calls"]["RunInstances"]
    launch(w, ok=False, says="POTREBBE ESSERE ACCESA", FAKE_FAIL=",".join(f"RunInstances:{n + i}:InternalError:after" for i in range(2, 30)))
    assert "collect.sh" in w.out and not w.state()["alarms"]
    # the same, and AWS does not even answer to "which machines are there"
    w.state(lambda s: (s["machines"].clear(), s["volumes"].clear(), s.update(blind=0)))
    n, looks = w.state()["calls"]["RunInstances"], w.state()["calls"]["DescribeInstances"]
    launch(w, ok=False, says="POTREBBE ESSERE ACCESA", FAKE_FAIL=",".join([f"RunInstances:{n + i}:InternalError:after" for i in range(2, 30)] + [f"DescribeInstances:{looks + i}:InternalError" for i in range(2, 30)]))
    assert "Non è stato cambiato altro" not in w.out and len([m for m in w.state()["machines"].values() if m["state"] == "running"]) == 1, w.out
    for _ in range(3):
        w.run("collect.sh", ok=True)
    assert len(w.state()["alarms"]) == 1 and len(w.left()) == 6, w.left()         # it puts the alarm back
    w.state(lambda s: (s["machines"].clear(), s["volumes"].clear(), s["alarms"].clear(), s.update(blind=0)))
    # AWS does not say whether the run has started: the machine stays, with its alarm
    w.console("")
    launch(w, ok=False, says="non so se la corsa è partita", FAKE_FAIL="GetConsoleOutput:*:InternalError")
    assert len(w.left()) == 6, w.left()
    w.state(lambda s: (s["machines"].clear(), s["volumes"].clear(), s["alarms"].clear()))
    launch(w, ok=False, says="non c'è al commit", FNX_PAYLOAD="lab/none.sh")
    launch(w, ok=False, says="non ammessi", FNX_PAYLOAD="lab/$(id).sh")
    launch(w, ok=False, says="non ammessi", FNX_FILES="../../etc/passwd")
    launch(w, ok=False, says="agfi-", FNX_AGFI="afi-0123")
    launch(w, ok=False, says="stesso nome", FNX_FILES=PAYLOAD)


def test_collect_never_started(w):
    w.create()
    w.console("FNX|START|now\n")
    launch(w)
    w.console("only the kernel\n")
    w.run("collect.sh", ok=True, says="Non ancora finita")
    w.state(lambda s: s["machines"][machine(w)["id"]].update(launch=time.time() - 25 * 60))
    w.run("collect.sh", ok=True, says="Non ancora finita", FAKE_FAIL="GetConsoleOutput:*:InternalError")      # no console: not known, not touched
    w.state(lambda s: s.update(immortal=True))
    w.run("collect.sh", ok=False, says="TERMINAZIONE NON CONFERMATA")
    assert len(w.state()["alarms"]) == 1, "the outside brake was removed from a machine that is on"
    w.state(lambda s: s.update(immortal=False))
    w.run("collect.sh", ok=True, says="mai partita")
    assert len(w.left()) == 3


def live(w):
    """A run that has been going for 10 hours: started, one copy on S3."""
    started(w)
    m = machine(w)
    w.state(lambda s: (s["machines"][m["id"]].update(launch=time.time() - 600 * 60), s["buckets"][w.bucket()]["objects"].update(
        {f"results/{m['tags']['fnx-run']}/{k}": {"size": 1} for k in ("STARTED", "partial.tar.gz")})))
    return m["id"]


def test_collect_leaves_a_live_run(w):
    """The console may be silent for many reasons: never a reason to end a run that has left a sign."""
    i = live(w)
    for text, fail in (("FNX|START|now\nFNX|PROGRESS|x\n", "GetConsoleOutput:%d:InternalError"), ("", ""), ("FNX|START|now\n" + "[ 1.0] kernel says something\n" * 3000, ""),
                       ("", "GetConsoleOutput:*:InternalError"), ("", "ListObjectsV2:*:InternalError"), ("", "ListBuckets:*:InternalError")):
        w.console(text)
        n = w.state()["calls"].get("GetConsoleOutput", 0) + 1
        w.run("collect.sh", FAKE_FAIL=fail % n if "%d" in fail else fail)
        assert w.state()["machines"][i]["state"] == "running" and len(w.state()["alarms"]) == 1, (text[:50], fail, w.out)
    # the console alone is enough too, and with two buckets the machine is looked at all the same
    w.state(lambda s: s["buckets"][w.bucket()]["objects"].clear())
    w.console("FNX|START|now\n")
    w.run("collect.sh", ok=True, says="Non ancora finita")
    w.state(lambda s: (s["buckets"].update({"fnx-afi-aaaaaaaaaaaa": {"objects": {}, "private": True, "tags": {}, "rules": []}}), s["machines"][i].update(launch=time.time() - 2000 * 60)))
    w.run("collect.sh", ok=False, says="oltre il tetto")
    assert "più di un deposito" in w.out and w.state()["machines"][i]["state"] == "terminated"


def test_collect_with_two_buckets(w):
    """The signs of a run are in the bucket it writes to, whatever the choice for the results; and without S3 the cap still holds."""
    i = live(w)
    w.console("")
    w.state(lambda s: s["buckets"].update({"fnx-afi-aaaaaaaaaaaa": {"objects": {}, "private": True, "tags": {"fnx-prova": "f2-exchange"}, "rules": []}}))
    w.run("collect.sh", ok=True, says="Non ancora finita", FNX_BUCKET="fnx-afi-aaaaaaaaaaaa")
    assert w.state()["machines"][i]["state"] == "running"
    w.state(lambda s: s["machines"][i].update(launch=time.time() - 2000 * 60))
    w.run("collect.sh", ok=False, says="oltre il tetto", FAKE_FAIL="ListObjectsV2:*:InternalError")
    assert w.state()["machines"][i]["state"] == "terminated"


def test_collect_does_not_know(w):
    """S3 does not say whether the run has finished: neither does collect.sh, and it asks to be run again at once."""
    started(w)
    run_machine(w)
    n = w.state()["calls"].get("ListObjectsV2", 0) + 1
    w.run("collect.sh", ok=False, says="non so se ha finito", FAKE_FAIL=f"ListObjectsV2:{n}:InternalError")
    assert "Non ancora finita" not in w.out and "impronta giusta" in w.out and len(w.state()["alarms"]) == 1, w.out
    w.run("collect.sh", ok=True, says="ha finito")
    assert len(w.left()) == 3, w.left()


# ---------------------------------------------------------------- the machine
def run_machine(w, expect="END|ok|salvato", limits="", minute=1, **env):
    """The user data, as the machine runs it. shutdown and poweroff are recorded; a minute lasts one second."""
    d = tempfile.mkdtemp(dir=w.dir)
    b = d + "/bin"
    os.makedirs(b)
    for name in ("shutdown", "poweroff"):
        with open(f"{b}/{name}", "w") as f:
            f.write(f'#!/bin/bash\necho "$(date +%s.%N) {name} $*" >> {d}/brakes\n')
        os.chmod(f"{b}/{name}", 0o755)
    open(d + "/console", "w").close()
    with open(d + "/limits", "w") as f:
        f.write(limits)
    subprocess.run(["bash", w.aws + "/user-data.sh"], capture_output=True, timeout=250, env={
        **w.env, "PATH": f"{b}:{env.pop('PATH', w.env['PATH'])}", "FAKE_AS": "machine", "FNX_DIR": d + "/fnx", "FNX_CON": d + "/console", "FNX_MIN_S": str(minute), "FNX_BRAKE_S": "3",
        "FNX_LIMITS": d + "/limits", **env})
    w.lines = open(d + "/console").read()
    w.brakes = open(d + "/brakes").read()
    w.machine_dir = d + "/fnx"
    assert expect in w.lines, w.lines + open(d + "/fnx/on_machine.log").read()[-3000:]
    assert "shutdown -h +1330" in w.brakes.splitlines()[0], w.brakes
    assert re.search(r"shutdown -h \+(5|10)\b", "\n".join(w.brakes.splitlines()[1:])), w.brakes
    return w.lines


def started(w):
    w.create()
    w.console("FNX|START|now\n")
    launch(w)


FAST = "CAP_MIN=400\nPREP_MAX_MIN=8\nRUN_MAX_MIN=40\nSAVE_MAX_MIN=40\nSTALL_MIN=12\nPARTIAL_EVERY_MIN=6\nHOLD_MIN=40\n"


def test_machine_brakes(w):
    """A minute lasts one second here."""
    started(w)
    t = time.time()
    run_machine(w, "END|ERRORE ferma da 12 minuti|salvato", FAST, 1, FAKE_RUN="stall")
    assert "ended by the signal" in open(w.machine_dir + "/out/run.log").read()
    run_machine(w, "END|tempo massimo|salvato", FAST, 1, FAKE_RUN="forever")
    assert "PROGRESS|" in w.lines and any(k.endswith("/partial.tar.gz") for k in w.objects()), w.lines
    run_machine(w, "END|ERRORE preparazione: time|salvato", FAST, 1, FAKE_PREPARE="forever")
    run_machine(w, "END|ERRORE preparazione: code 3|salvato", FAST, 1, FAKE_PREPARE="fail")
    run_machine(w, "END|ERRORE corsa: code 7|salvato", FAST, 1, FAKE_RUN="fail")
    run_machine(w, "END|ok|salvato", FAST, 1, FAKE_RUN="child")                  # a process left behind does not stay
    run_machine(w, "END|ok|salvato", FAST, 1, FAKE_RUN="escaped")                # nor one that has left the group and goes on writing in the results
    left = [c for c in w.processes().values() if "sleep 98765" in c or "sleep 0.0123" in c]
    assert not left, f"a process of the payload is still there: {left}"
    assert time.time() - t < 280


def test_machine_deaf(w):
    """A payload that ignores SIGTERM: SIGKILL after a minute. The poweroff in reserve arrives anyway."""
    started(w)
    run_machine(w, "END|ERRORE ferma da 12 minuti|salvato", FAST, 1, FAKE_RUN="deaf")
    assert "poweroff -f" in w.brakes, w.brakes


def test_machine_without_s3(w):
    started(w)
    run_machine(w, "END|ERRORE questa macchina non scrive nel deposito|non salvato", FAST, 1, FAKE_FAIL="PutObject:*:AccessDenied")
    assert "prepare" not in w.lines
    first = w.state()["calls"].get("PutObject", 0)
    # the probe passes, the results do not for a while
    w.state(lambda s: s["calls"].update(PutObject=0))
    run_machine(w, "END|ok|salvato", FAST, 1, FAKE_FAIL=",".join(f"PutObject:{n}:SlowDown" for n in range(3, 8)))
    assert "risultati non salvati, riprovo" in w.lines and first
    # never: it stays on for HOLD_MIN, then off, and it says so
    w.state(lambda s: s["calls"].update(PutObject=0))
    run_machine(w, "END|ok|non salvato", FAST.replace("HOLD_MIN=40", "HOLD_MIN=10"), 1, FAKE_FAIL=",".join(f"PutObject:{n}:SlowDown" for n in range(3, 99)))


def test_machine_archive(w):
    """tar: a file that changes while it is read is not a failure; a real failure is tried again, and does not ruin the hourly copy."""
    started(w)
    b = os.path.join(w.dir, "tar")
    os.makedirs(b)
    for codes, says in (("1 1 1 1 1 1 1 1 1", "END|ok|salvato"), ("2 2 0 0 0", "END|ok|salvato"), ("2 " * 99, "END|ok|non salvato")):
        w.state(lambda s: [s["buckets"][w.bucket()]["objects"].pop(k) for k in w.objects() if k.startswith("results/")])
        with open(b + "/codes", "w") as f:
            f.write(codes)
        with open(b + "/tar", "w") as f:                                        # the real tar, then the exit code of the turn; 2: half an archive
            f.write(f"""#!/bin/bash
read -r code rest < {b}/codes; echo "$rest" > {b}/codes
/usr/bin/env -i PATH=/usr/bin:/bin tar "$@" || exit
[ "$code" != 2 ] || echo broken > "$2"
exit "$code"
""")
        os.chmod(b + "/tar", 0o755)
        run_machine(w, says, FAST.replace("HOLD_MIN=40", "HOLD_MIN=12"), 1, PATH=f"{b}:{w.env['PATH']}")
        done = [k for k in w.objects() if k.endswith("results.tar.gz")]
        assert bool(done) == ("non" not in says), w.objects()
        assert not done or tarfile.open(blob(w, done[0])).getmember("out/made_by_run")
        assert ("non riuscito" in w.lines) == codes.startswith("2"), w.lines
    w.state(lambda s: [s["buckets"][w.bucket()]["objects"].pop(k) for k in w.objects() if k.startswith("results/")])
    # a tar that takes 90 minutes: the hourly copy is given up, and it says so, and the run still ends at its limit. The one at the end takes 20, and there is time for it
    with open(b + "/tar", "w") as f:
        f.write(f"""#!/bin/bash
if [[ "$2" == *partial* ]]; then [[ " $* " == *" --exclude-from="* ]] || exec sleep 90; else sleep 20; fi
exec /usr/bin/env -i PATH=/usr/bin:/bin tar "$@"
""")
    run_machine(w, "END|tempo massimo|salvato", FAST, 1, FAKE_RUN="forever", PATH=f"{b}:{w.env['PATH']}")
    at = int(re.search(r"FNX\|run\|(\d+)s\|time", w.lines)[1])
    assert at < 75, f"stopped at minute {at}\n{w.lines}"
    assert "copia di ogni ora saltata" in w.lines and "archivio dei risultati non riuscito" not in w.lines, w.lines
    assert any(k.endswith("results.tar.gz") for k in w.objects()) and not any(k.endswith("partial.tar.gz") for k in w.objects()), w.objects()             # nor one with a part of the files


def test_pack(w):
    """pack() of on_machine.sh, alone, in every case: how each try of tar goes, for the last archive and for the hourly one. 12 seconds in all."""
    text = open(os.path.join(HERE, "..", "on_machine.sh"), encoding="utf-8").read()
    pack = text[text.index("\nzip() {"):text.index("\nfinish() {")]
    tar = """#!/bin/bash
if [[ " $* " != *" --exclude-from="* ]]; then how=$WHOLE; elif [ "$WHOLE" = big ] && [ ! -e "$D/second" ]; then : > "$D/second"; how=$COMPRESSED; else how=$PLAIN; fi
case $how in slow) echo half > "$2"; exec sleep 30;; fail) echo half > "$2"; exit 2;; big) head -c 5000 /dev/zero > "$2";; fits) echo "$how" > "$2";; esac
"""
    # how the whole goes, then the one chosen by compressed size, then the one by plain size; is the last archive saved, is the hourly one
    cases = [("fits", "-", "-", 1, 1), ("fail", "-", "-", 0, 0), *(("slow", "-", p, p == "fits", 0) for p in ("fits", "slow", "fail", "big")),
             ("big", "fits", "-", 1, 0), ("big", "fail", "-", 0, 0), *(("big", c, p, p == "fits", 0) for c in ("big", "slow") for p in ("fits", "slow", "fail", "big"))]

    def one(x):
        (whole, compressed, plain, last, hourly), what = x
        d = os.path.join(w.dir, "-".join(("pack", whole, compressed, plain, what)))
        os.makedirs(d + "/bin")
        os.makedirs(d + "/out")
        for name, size in (("small", 10), ("large", 9000)):
            open(f"{d}/out/{name}", "w").write("x" * size)
        open(d + "/bin/tar", "w").write(tar)
        os.chmod(d + "/bin/tar", 0o755)
        script = f'D={d}; FNX_OUT=$D/out; S3_LIMIT=4000; T0=$(date +%s); now() {{ echo $(($(date +%s) - T0)); }}; say() {{ echo "$*"; }}\n{pack}\npack "$D/a.tar.gz" 12 {what}; echo "rc=$? $(now)"'
        p = subprocess.run(["bash", "-uc", script], capture_output=True, text=True, timeout=60, env=dict(PATH=f"{d}/bin:/usr/bin:/bin", D=d, WHOLE=whole, COMPRESSED=compressed, PLAIN=plain))
        rc, at = map(int, re.search(r"rc=(\d+) (\d+)", p.stdout).groups())
        good = last if what == "last" else hourly
        assert (rc == 0) == bool(good) and at <= 12, (x, p.stdout, p.stderr)
        assert not good or open(d + "/a.tar.gz").read() == "fits\n", x                 # and it is a whole archive
        assert not good or ("restano fuori 1 file" in p.stdout) == (whole != "fits"), (x, p.stdout)
    with concurrent.futures.ThreadPoolExecutor(12) as pool:
        list(pool.map(one, [(c, what) for c in cases for what in ("last", "hourly")]))


def test_pack_nothing_out(w):
    """No time for the first try, but all the files are under the limit: they are all there, and nobody says that some are lost."""
    text = open(os.path.join(HERE, "..", "on_machine.sh"), encoding="utf-8").read()
    pack = text[text.index("\nzip() {"):text.index("\nfinish() {")]
    os.makedirs(w.dir + "/bin2")
    os.makedirs(w.dir + "/out")
    open(w.dir + "/out/small", "w").write("x")
    open(w.dir + "/bin2/tar", "w").write('#!/bin/bash\n[[ " $* " == *" --exclude-from="* ]] || exec sleep 30\nexec /usr/bin/tar "$@"\n')
    os.chmod(w.dir + "/bin2/tar", 0o755)
    script = f'D={w.dir}; FNX_OUT=$D/out; S3_LIMIT=4000; T0=$(date +%s); now() {{ echo $(($(date +%s) - T0)); }}; say() {{ echo "$*"; }}\n{pack}\npack "$D/a.tar.gz" 8 last; echo rc=$?'
    p = subprocess.run(["bash", "-uc", script], capture_output=True, text=True, timeout=60, env=dict(PATH=f"{w.dir}/bin2:/usr/bin:/bin"))
    assert p.stdout == "rc=0\n", (p.stdout, p.stderr)
    with tarfile.open(w.dir + "/a.tar.gz") as t:
        assert sorted(t.getnames()) == ["out", "out/small"]


def test_machine_too_much(w):
    """More than S3 takes in one file: the big files stay out, by name, and the rest is saved. A name with odd characters is only a name."""
    started(w)
    run_machine(w, "END|ok|salvato", FAST, 1, FAKE_RUN="big", FNX_S3_LIMIT="1000000")
    assert "restano fuori 1 file" in w.lines, w.lines
    done = next(k for k in w.objects() if k.endswith("results.tar.gz"))
    with tarfile.open(blob(w, done)) as t:
        names = t.getnames()
        assert "out/made_by_run" in names and "out/big[1]*.bin" not in names and t.extractfile("out/left-out.txt").read() == b"out/big[1]*.bin\n", names
    w.run("collect.sh", ok=True, says="1 file troppo grandi NON sono stati salvati")
    # the same without DONE
    w.state(lambda s: [s["buckets"][w.bucket()]["objects"].pop(k) for k in w.objects() if k.endswith(("/DONE", "/COLLECTED"))])
    w.run("collect.sh", ok=True, says="alcuni file troppo grandi NON sono stati salvati")
    # there is no time to compress everything (it takes 300 minutes, and the cap is at 120): the same file stays out, and the rest is saved
    w.state(lambda s: [s["buckets"][w.bucket()]["objects"].pop(k) for k in w.objects() if k.startswith("results/")])
    b = os.path.join(w.dir, "slow")
    os.makedirs(b)
    with open(b + "/tar", "w") as f:
        f.write("""#!/bin/bash
[[ " $* " == *" --exclude-from="* ]] || exec sleep 300
exec /usr/bin/env -i PATH=/usr/bin:/bin tar "$@"
""")
    os.chmod(b + "/tar", 0o755)
    run_machine(w, "END|ok|salvato", FAST.replace("CAP_MIN=400", "CAP_MIN=120"), 1, FAKE_RUN="big", FNX_S3_LIMIT="1000000", PATH=f"{b}:{w.env['PATH']}")
    assert "restano fuori 1 file" in w.lines and "archivio dei risultati non riuscito" not in w.lines, w.lines
    # and when no file is big, but they are many: as many as fit, the smallest first
    w.state(lambda s: [s["buckets"][w.bucket()]["objects"].pop(k) for k in w.objects() if k.startswith("results/")])
    run_machine(w, "END|ok|salvato", FAST, 1, FAKE_RUN="many", FNX_S3_LIMIT="1000000")
    done = next(k for k in w.objects() if k.endswith("results.tar.gz"))
    assert os.path.getsize(blob(w, done)) < 1000000
    with tarfile.open(blob(w, done)) as t:
        names = t.getnames()
        out = t.extractfile("out/left-out.txt").read().decode().split()
    kept = [f"out/part{i}" for i in range(1, 21) if f"out/part{i}" in names]
    assert "out/progress.txt" in names and "out/made_by_run" in names and len(kept) >= 7 and sorted(kept + out) == sorted(f"out/part{i}" for i in range(1, 21)), names
    assert kept == [f"out/part{i}" for i in range(1, len(kept) + 1)], kept


def test_folder_too_small(w):
    """The results do not fit in the folder of CloudShell: it says so, they stay in the bucket, and the rest of the command goes on."""
    w.create()
    w.console("FNX|START|now\n")
    launch(w)
    run_machine(w)
    w.state(lambda s: (s["machines"][machine(w)["id"]].update(state="terminated"), s["volumes"].clear()))
    small = w.dir + "/small"
    os.makedirs(small)
    with open(small + "/df", "w") as f:
        f.write("#!/bin/bash\necho Avail; echo 1000\n")
    os.chmod(small + "/df", 0o755)
    w.run("collect.sh", ok=False, says="NON scaricati", PATH=f"{small}:{w.env['PATH']}")
    assert "alarm" not in " ".join(w.left()) and not any(k.endswith("COLLECTED") for k in w.objects()), w.out
    # another folder does not outlive the session of CloudShell: they are not marked until somebody says that they have them
    run = w.objects_run()
    w.run("collect.sh", ok=False, says="sparisce a fine sessione", FNX_FOLDER=w.dir + "/other")
    assert os.path.exists(f"{w.dir}/other/fnx-f2x-{run}/results.tar.gz")
    w.run("storage.sh", "delete", ok=False, says="non sono mai stati scaricati")
    w.run("collect.sh", ok=True, says="segnati come presi", FNX_PRESI=run)
    w.run("collect.sh", ok=True, says="già scaricati")
    w.run("collect.sh", ok=True, says="impronta giusta", FNX_RISCARICA=run)
    # a marked run downloaded again in a folder that vanishes is not marked any more, whatever FNX_PRESI says
    w.run("collect.sh", ok=False, says="sparisce a fine sessione", FNX_RISCARICA=run, FNX_PRESI=run, FNX_FOLDER=w.dir + "/third")
    assert os.path.exists(f"{w.dir}/third/fnx-f2x-{run}/results.tar.gz")
    w.run("storage.sh", "delete", ok=False, says="non sono mai stati scaricati")
    # and one that is already there does not take the room of itself
    size = os.path.getsize(f"{w.home}/fnx-f2x-{run}/results.tar.gz")
    with open(small + "/df", "w") as f:
        f.write(f"#!/bin/bash\necho Avail; echo {1000000 + 1}\n")
    assert size > 1
    w.run("collect.sh", ok=True, says="impronta giusta", FNX_RISCARICA=run, PATH=f"{small}:{w.env['PATH']}")


def test_delete_names_everything(w):
    """What would be lost is named, all of it, before the yes that throws it away and also after."""
    w.create()
    keys = ["dcp/20261224-aaaaaaaaaaaa/a.tar", "dcp/20261224-bbbbbbbbbbbb/b.tar", "results/one/results.tar.gz", "results/two/partial.tar.gz"]
    w.state(lambda s: s["buckets"][w.bucket()]["objects"].update({k: {"size": 1} for k in keys}))
    names = [keys[0], keys[1], "results/one", "results/two"]
    for given, stops in (({}, True), ({"FNX_BUTTA_SINTESI": "si"}, True), ({"FNX_BUTTA_RISULTATI": "si"}, True), ({"FNX_BUTTA_SINTESI": "si", "FNX_BUTTA_RISULTATI": "si"}, False)):
        w.run("storage.sh", "delete", ok=not stops, says="non ho cancellato niente" if stops else "CANCELLATO TUTTO", **given)
        assert all(n in w.out for n in names), w.out
        assert not stops or len(w.objects()) >= 4


def test_bucket_still_listed(w):
    """AWS goes on listing a deleted bucket for a while: https://repost.aws/knowledge-center/s3-listing-deleted-bucket"""
    w.create()
    w.state(lambda s: s.update(ghost_lists=3))
    w.run("storage.sh", "delete", ok=True, says="CANCELLATO TUTTO")
    w.create()
    assert len(w.left()) == 3 and "deposito creato" in w.out, w.out


def test_machine_files(w):
    """A file different from the one of the launch: no run."""
    started(w)
    data = open(w.aws + "/user-data.sh").read()
    for old, new, says in ((r" lab/rtl-fpga/f2-exchange-prep/aws/limits.sh;", " lab/rtl-fpga/f2-exchange-prep/aws/common.sh;", "END|ERRORE file"),
                           (r"= [0-9a-f]{64} \]", "= 0 ]", "END|ERRORE on_machine.sh"), (r'FNX_PRINTS="[^"]*"', 'FNX_PRINTS=""', "END|ERRORE solo 0 file")):
        changed = re.sub(old, new, data)
        assert changed != data, old
        open(w.aws + "/user-data.sh", "w").write(changed)
        run_machine(w, says) if "on_machine.sh" not in says else run_user_data_only(w, says)
        assert "prepare" not in w.lines


def run_user_data_only(w, says):
    try:
        run_machine(w, says)
    except FileNotFoundError:                                                   # on_machine.sh did not start: no log of its own
        pass
    assert says in w.lines and "shutdown -h +5" in w.brakes, w.lines


def test_limits(w):
    """The sums that keep the brakes in order."""
    good = open(AWS + "/limits.sh").read()
    check = ". %s/common.sh; read_limits %s && echo GOOD"
    for change, says in (({}, "GOOD"), ({"CAP_MIN": 1445}, "al più 1440"), ({"CAP_MIN": 1332}, "multiplo di 5"), ({"RUN_MAX_MIN": 1205}, "più corto della somma"), ({"STALL_MIN": "x"}, "illeggibile"),
                         ({"HOLD_MIN": 0}, "illeggibile")):
        text = good
        for k, v in change.items():
            text = re.sub(rf"(?m)^{k}=.*$", f"{k}={v}", text)
        path = w.dir + "/limits.sh"
        open(path, "w").write(text)
        p = subprocess.run(["bash", "-c", check % (AWS, path)], env=w.env, capture_output=True, text=True)
        assert says in p.stdout + p.stderr, (change, p.stdout + p.stderr)
    a = subprocess.run([sys.executable, AWS + "/cost.py"], capture_output=True, text=True, check=True).stdout
    b = subprocess.run(["awk", "-F=", "-f", AWS + "/cost.awk", AWS + "/limits.sh"], capture_output=True, text=True, check=True).stdout
    assert a == b and "45.36 EUR" in a, (a, b)


def test_no_network(w):
    for script, args in (("storage.sh", ["create"]), ("storage.sh", ["delete"]), ("make_afi.sh", []), ("delete_afi.sh", []), ("launch.sh", []), ("collect.sh", [])):
        w.run(script, *args, ok=False, says="rilancia", FAKE_NO_NETWORK="1", FNX_SI="si", FNX_PAYLOAD=PAYLOAD)
        assert not w.state()


# ---------------------------------------------------------------- every call fails once
def ready(w):
    w.create()
    w.save("save", w.bucket(), w.build(), "fnx")


def imaged(w):
    ready(w)
    w.run("make_afi.sh", ok=True)


def finished(w):
    started(w)
    run_machine(w)


def silent(w):
    live(w)
    w.console("")                                                               # the worst case: nothing on the console, only the sign on S3


def can_launch(w):
    w.create()
    w.console("FNX|START|now\n")


def go_launch(w, **e):
    rc = launch(w, ok=None, **e)
    w.mark = len(w.state()["log"])                                              # what comes next is not launch.sh
    on = [m for m in w.state()["machines"].values() if m["state"] != "terminated"]
    assert len(on) <= 1, "two machines are on"
    if on and rc:                                                               # a machine is on after an error: the message must say it, collect.sh must see it
        assert "collect.sh" in w.out, w.out
    if on:
        said = w.out
        w.run("collect.sh", ok=True)
        w.out = said
        assert f"fnx-f2x-{on[0]['id']}" in w.state()["alarms"], "a machine without the outside brake"
    return rc if not on else 0


def command(script, *args, **more):
    return lambda w, **e: w.run(script, *args, **more, **e)


SWEEP = {"create": (lambda w: None, command("storage.sh", "create", FNX_SI="si")), "delete": (imaged, command("storage.sh", "delete")), "afi": (ready, command("make_afi.sh")),
         "delete_afi": (imaged, command("delete_afi.sh", FNX_AFI="afi-%017x" % 1)), "launch": (can_launch, go_launch), "collect": (finished, command("collect.sh")),
         "live": (silent, command("collect.sh"))}


def again(w):
    """a run already collected, wanted again"""
    finished(w)
    assert SWEEP["collect"][1](w) == 0, w.out


SWEEP["again"] = (again, lambda w, **k: command("collect.sh", FNX_RISCARICA=w.objects_run())(w, **k))


def kind(left):
    return sorted(x.split()[0] for x in left)


def sweep(name):
    prepare, go = SWEEP[name]
    start = World()
    prepare(start)
    w = start.copy()
    calls0, before = dict(w.state().get("calls", {})), len(w.state().get("log", []))
    assert go(w) == 0, w.out
    end, done = kind(w.left()), w.state()["log"][before:getattr(w, "mark", None)]
    w.end()
    seen, jobs = dict(calls0), []
    for op in done:
        seen[op] = seen.get(op, 0) + 1
        jobs += [(op, seen[op], ""), (op, seen[op], ":after")]

    def one(job):
        op, n, after = job
        v = start.copy()
        rc = go(v, FAKE_FAIL=f"{op}:{n}:InternalError{after}")
        first = v.out
        assert v.state()["fired"] == 1, f"{name} {job}: the error did not happen"
        if rc:
            assert "ERRORE" in first, first
        tries = 0
        while rc and tries < 3:
            rc, tries = go(v), tries + 1
        assert rc == 0, f"{name} {job}: it does not recover\n{first}\n----\n{v.out}"
        assert kind(v.left()) == end, f"{name} {job}: left {v.left()} instead of {end}\n{first}\n----\n{v.out}"
        v.end()
    return start, jobs, one


def test(f):
    w = World()
    try:
        f(w)
    finally:
        w.end()


def main():
    names = [a for a in sys.argv[1:] if not a.startswith("--")]
    failed = 0
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "4"))) as pool:
        starts, work = [], {}
        if "--sweep" in sys.argv:
            for name in names or SWEEP:
                start, jobs, one = sweep(name)
                starts.append(start)
                print(f"{name}: {len(jobs)} errors to try", flush=True)
                work.update({pool.submit(one, j): (name, j) for j in jobs})
        else:
            work = {pool.submit(test, f): k for k, f in list(globals().items()) if k.startswith("test_") and (not names or k in names or k[5:] in names)}
        for f in concurrent.futures.as_completed(work):
            e = f.exception()
            if e:
                failed += 1
                print(f"FAILED {work[f]}: {type(e).__name__}: {e}", flush=True)
            elif "--sweep" not in sys.argv:
                print(f"ok {work[f]}", flush=True)
        for start in starts:
            start.end()
    print(f"{len(work)} tests, {failed} failed")
    sys.exit(bool(failed) or not work)


if __name__ == "__main__":
    main()
