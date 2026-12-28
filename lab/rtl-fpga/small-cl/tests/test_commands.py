"""The AWS commands of the small circuit (aws/make_commands.py), with a fake AWS and a fake Vivado: nothing is spent and nothing goes on the network.
  machine   sulla_macchina.sh with FNX_AFI, one case at a time (machine_afi_cases.sh)
  account   lancia.sh, raccogli.sh, storage.sh, make_afi.sh of this folder, behind the real AWS CLI (f2-exchange-prep/aws/tests/fake_aws.py)
  same      without FNX_AFI, at the place of the originals: the tests of their owners pass, and the calls to AWS and the user data are the same
Use: python3 test_commands.py [machine|account|same] [case ...]     environment: FNX_TCLSH, FNX_KIT_BASE, AWS_FPGA, FNX_AWSCLI. JOBS=4"""
import base64
import concurrent.futures
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
OURS = os.path.join(os.path.dirname(HERE), "aws")
LAB = os.path.normpath(os.path.join(HERE, "..", ".."))
ROOT = os.path.normpath(os.path.join(LAB, "..", ".."))
F2X_TESTS = os.path.join(LAB, "f2-exchange-prep", "aws", "tests")
sys.path[:0] = [F2X_TESTS, OURS]
import make_commands  # noqa: E402
import test_aws  # noqa: E402

SHAPE = "4 3 32768 fff 210 512 bram 14 0"
ENV = {"FNX_CORE_X": "4", "FNX_CORE_Y": "3", "FNX_PAROLE": "32768", "FNX_MASCHERA": "2048'hfff", "FNX_MHZ": "210", "FNX_CODA": "512", "FNX_CASSETTA": "bram", "FNX_STADI": "14", "FNX_CORSIA": "0"}
CASES = "chiaro cifrato muto non_cifrato cifrato_da_solo violata lento interrotti frequenza nascosti salvataggio secondo torna torna_tardi taglia coda stadi coda_ignota coda_nascosta corsia corsia_ignota forma dopo copia tardi".split()
PATHS = ["core-v4-shell", "core-v4/rtl", "lane-circuit/rtl", "fase3", "scambio-pcim/rtl", "exchange-shell/rtl", "n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v", "small-cl/aws", "cl-v4-exchange/frozen",
         "cl-v4-clock/bench", "f2-exchange-prep/aws"]


def tree(folder, option=True, graft=False):
    """A copy of the files the commands use. graft: with the option, at the place of the originals"""
    lab = os.path.join(folder, "lab", "rtl-fpga")
    for p in PATHS:
        if os.path.exists(os.path.join(LAB, p)):
            to = os.path.join(lab, p)
            os.makedirs(os.path.dirname(to), exist_ok=True)
            (shutil.copytree if os.path.isdir(os.path.join(LAB, p)) else shutil.copy)(os.path.join(LAB, p), to)
    if graft:
        make_commands.graft(folder)
    return lab


def swap(text, old, new, n=1):
    assert text.count(old) == n, f"«{old}» is there {text.count(old)} times, not {n}"
    return text.replace(old, new)


# ---------------------------------------------------------------- the machine
FAKE_BUILD = r'''    c=$(cat $T/afi_case); post=$CL_DIR/build/src_post_encryption; key=$HDK_SHELL_DIR/build/scripts/vivado_keyfile.txt; hidden=0
    mkdir -p $post; cp $CL_DIR/design/* $post/
    if { [ "$ENCRYPT" = 1 ] && [ $c != non_cifrato ]; } || [ $c = cifrato_da_solo ]; then
      for f in $post/*.v $post/*.sv $post/*.vh; do printf '`pragma protect begin_protected\nAAAA\n`pragma protect end_protected\n' > $f; done
      grep -q '^`pragma protect control xilinx_schematic_visibility = "true"$' $key || hidden=1; [ $c != nascosti ] || hidden=1; [ $c != cifrato_da_solo ] || hidden=0
    fi
    # the real check_crossings.tcl writes its lines. Hidden names: no cell is found; if not, the circuit is taken as good
    sed -n 's/^source {\(.*check_crossings.tcl\)}$/source {\1}/p; s/^\(fnxk_check_or_stop .*\)$/\1/p' synth_fnx_cl_f2.tcl build_level_1_cl.tcl > $T/checks.tcl
    [ $c != frequenza ] || sed -i 's/^fnxk_check_or_stop [0-9.]*/fnxk_check_or_stop 200/' $T/checks.tcl
    { [ $hidden = 1 ] && echo 'proc get_cells {args} {}' || echo 'rename source s; proc source {f} { s $f; proc fnxk_check {mhz} {} }'; cat $T/checks.tcl; } > $T/run_checks.tcl
    __TCLSH__ $T/run_checks.tcl >> $LOGF 2>&1 || { echo "ERROR: [Common 17-39] finto" >> $LOGF; exit 1; }
    case $c in salvataggio|torna|torna_tardi) touch $T/s3_down;; esac
    # the build stops after the finished circuit is written, before the package
    [ $c != dopo ] || { mkdir -p $CL_DIR/build/checkpoints; for s in post_synth post_link post_opt post_place post_phys_opt post_route; do echo "DCP $s" > $CL_DIR/build/checkpoints/fnx_cl_f2.$BUILD_TAG.$s.dcp; done; exit 1; }
'''


def machine_script(lab):
    """test_macchina.sh up to its first case, for the files of small-cl/aws"""
    text = open(os.path.join(LAB, "core-v4-shell", "aws", "test_macchina.sh")).read()
    text = text[:text.index("if vuole passa; then corri passa")]
    text = text.replace("lab/rtl-fpga/core-v4-shell/aws/", "lab/rtl-fpga/small-cl/aws/")
    line = next(x for x in text.splitlines() if "FNXK CROSSING OK (\\2)" in x)
    text = swap(text, line + "\n", FAKE_BUILD)
    text = swap(text, 's|__TCLSH__|$TCLSH|"', 's|__TCLSH__|$TCLSH|g"')
    text = swap(text, "proc fnxk_late {} {}", 'proc fnxk_late {} { set f [open __T__/afi_case]; set c [string trim [read $f]]; close $f; return [expr {$c eq "lento" ? "late" : ""}] }')
    text = swap(text, "{$k < [misura NX] * [misura NY]}", "{$k < [misura NX] * [misura NY] - $::LESS}")
    text = swap(text, "proc misura {n}", "set f [open __T__/afi_case]; set c [string trim [read $f]]; close $f; set LESS [expr {$c eq \"taglia\"}]; set SHORT [expr {$c eq \"coda\" ? 8 : $c eq \"coda_nascosta\" ? 6 : $c eq \"stadi\" ? 5 : 0}]; set WITH [expr {$c eq \"corsia\"}]; if {$c eq \"corsia_ignota\"} { rename puts puts_vero; proc puts {args} { if {![string match {FNX|corsia_costruita*} [lindex $args end]]} { puts_vero {*}$args } } }; set OTHER [expr {$c eq \"coda_ignota\" ? {x_other} : {x_w}}]\nproc misura {n}")
    text = swap(text, "[expr {[misura L] - 1}]; lappend r", "[expr {[misura L] - 1 - ($::SHORT == 5 && $k == 11)}]; lappend r")
    text = swap(text, "[file exists $::T/corsia_sbagliata]", "$::WITH")
    text = swap(text, "$c/x_w_reg", "$c/[expr {$k == 11 ? $::OTHER : {x_w}}]_reg")
    text = swap(text, "[misura XF] == 256 ? 8 : 9", "$::SHORT > 5 && $k == 11 ? $::SHORT : [misura XF] == 256 ? 8 : 9")
    text = swap(text, "lappend r $c/cas_reg_", "if {$::SHORT == 6 && $k < 3} { if {$k != 0} { lappend r $c/cas_reg_lutram_1 }; if {$k != 1} { lappend r $c/xf_reg_bram_1 } }; lappend r $c/cas_reg_")
    text = swap(text, "  */rapporti.tcl)\n", r'''  */afi_encrypt.tcl)
    [ $(cat $T/afi_case) != copia ] || { echo "ERROR: [Common 17-345] A valid license was not found for feature finto"; echo "FNX|afi_copia|Vivado: licenza"; exit 1; }
    { echo 'proc open_checkpoint {f} { set ::from $f }; proc write_checkpoint {args} { if {[lrange $args 0 1] ne "-force -encrypt"} {error usage}; set f [open [lindex $args 2] w]; puts $f "ENCRYPTED DCP"; close $f }'
      echo "set argv [list $*]"; echo "source $SRC"; } > $T/encrypt_run.tcl
    exec __TCLSH__ $T/encrypt_run.tcl;;
  */rapporti.tcl)
    [ $(cat $T/afi_case) != torna ] || rm -f $T/s3_down
    [ $(cat $T/afi_case) != torna_tardi ] || touch $T/s3_back_soon
''')
    text = swap(text, "chmod +x $T/bin/* ", "sed -i \"s|__T__|$T|\" $T/stub.tcl\n" + r'''cat > $T/bin/aws <<EOS
#!/bin/bash
[ -f $T/s3_back_soon ] && [ ! -f $T/last_save ] && touch $T/last_save
[ -f $T/last_save ] && [ \$(( \$(date +%s) - \$(stat -c %Y $T/last_save) )) -gt 25 ] && rm -f $T/s3_down
[ -f $T/s3_down ] || { [ \$(cat $T/afi_case) = secondo ] && [[ "\$*" == *"--key dcp/fnx-"* ]]; } && { echo "An error occurred (SlowDown)" >&2; exit 254; }
[ \$(cat $T/afi_case) = muto ] && { echo "Could not connect to the endpoint URL" >&2; exit 255; }
FAKE_AS=machine exec __F2X__/bin/aws "\$@"
EOS
'''.replace("__F2X__", F2X_TESTS) + "chmod +x $T/bin/* ")
    cases = open(os.path.join(HERE, "machine_afi_cases.sh")).read()
    path = os.path.join(lab, "small-cl", "aws", "test_afi.sh")
    make_commands.write(path, text + cases)
    return path


def machine(case, folder):
    w = test_aws.World()
    try:
        w.create()
        lab = tree(folder)
        if case == "interrotti":
            path = os.path.join(lab, "small-cl", "aws", "tetto.sh")
            make_commands.write(path, open(path).read().replace("RAPPORTI_MAX_MIN=60", "RAPPORTI_MAX_MIN=0.1"))
        way = "cifrato" if case in ("cifrato", "non_cifrato", "nascosti") else "chiaro"
        env = {**os.environ, "TAGLIA": SHAPE, "AFI_CASE": case, "FAKE_AWS": w.aws, "FNX_AFI": way, "FNX_BUCKET": w.bucket(), "FNX_WAIT_S": "0"}
        p = subprocess.run(["bash", machine_script(lab)], env=env, capture_output=True, text=True, timeout=400)
        assert p.returncode == 0 and f"AFI CASE OK: {case}" in p.stdout, p.stdout[-6000:] + p.stderr[-1500:]
        return w.dir if case in ("chiaro",) else None
    finally:
        w.end()


# ---------------------------------------------------------------- the account
class World(test_aws.World):
    """The commands of small-cl/aws in the account of the tests of f2-exchange-prep, where the synthesis machine is an m7i.4xlarge"""
    def __init__(self):
        super().__init__()
        self.bin = os.path.join(self.dir, "bin")
        os.makedirs(self.bin)
        fake = open(os.path.join(F2X_TESTS, "fake_aws.py")).read().replace("f2.6xlarge", "m7i.4xlarge")
        fake = swap(fake, 'name = p["IamInstanceProfile"]["Name"]', 'name = p.get("IamInstanceProfile", {}).get("Name", "")')
        fake = swap(fake, 'need(st["profiles"].get(name', 'need(not name or st["profiles"].get(name')
        fake = swap(fake, 'need(len(p["ClientToken"]) <= 64, "InvalidParameterValue")', 'p.setdefault("ClientToken", str(st["serial"]))')
        fake = swap(fake, "def DescribeInstances(st, p):", 'def GetCallerIdentity(st, p):\n    return {"Account": ACCOUNT, "UserId": "x", "Arn": f"arn:aws:iam::{ACCOUNT}:root"}\n\n\ndef DescribeInstances(st, p):')
        make_commands.write(os.path.join(self.dir, "fake_aws.py"), fake)
        make_commands.write(self.bin + "/aws", open(F2X_TESTS + "/bin/aws").read())
        make_commands.write(self.bin + "/curl", swap(open(F2X_TESTS + "/bin/curl").read(), "ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.realpath(__file__)), *[\"..\"] * 6))", f"ROOT = {ROOT!r}"))
        for f in ("aws", "curl"):
            os.chmod(f"{self.bin}/{f}", 0o755)
        self.env.update(PATH=f"{self.bin}:{os.environ['PATH']}", FNX_ATTESA_S="0", **ENV)

    def ours(self, script, *args, **kw):
        test_aws_folder, test_aws.AWS = test_aws.AWS, OURS
        try:
            return self.run(script, *args, **kw)
        finally:
            test_aws.AWS = test_aws_folder


def ours(w, script, *args, ok=None, says="", **env):
    with open(os.path.join(OURS, script)) as f:
        p = subprocess.run(["bash", "-s", *args], stdin=f, capture_output=True, text=True, env={**w.env, **env}, timeout=300)
    w.out = p.stdout + p.stderr
    assert ok is None or (p.returncode == 0) == ok, f"{script} {args}: exit code {p.returncode}\n{w.out}"
    assert says in w.out, f"{script} {args}: '{says}' missing in\n{w.out}"
    assert not re.search("command not found|syntax error|unbound|TestFailed|Unknown options|comando inatteso", w.out), w.out


def save(w, *args, ok=True):
    p = subprocess.run(["bash", OURS + "/save_dcp.sh", *args], capture_output=True, text=True, env={**w.env, "FAKE_AS": "machine"}, timeout=100)
    w.out = p.stdout + p.stderr
    assert (p.returncode == 0) == ok, w.out


def account_launch(w):
    """Every reason not to start is found before a machine is on; with the option: permission, label, longer cap."""
    w.console("FNX|INIZIO|x\n")
    on = {"FNX_AFI": "chiaro", "FNX_BUCKET": "fnx-afi-0123456789ab"}
    ours(w, "lancia.sh", ok=False, says="unset FNX_AFI", FNX_AFI="afi-0123456789abcdef0")
    ours(w, "lancia.sh", ok=False, says="ci vuole il deposito", FNX_AFI="cifrato")
    ours(w, "lancia.sh", ok=False, says="ci vuole il deposito", FNX_AFI="cifrato", FNX_BUCKET="altro")
    assert not w.state(), "it called AWS"
    ours(w, "lancia.sh", ok=False, says="il deposito fnx-afi-0123456789ab non c'è", **on)
    w.create()
    on["FNX_BUCKET"] = w.bucket()
    roles = w.state()["profiles"]["fnx-afi-writer"]["roles"]
    w.state(lambda s: s["profiles"]["fnx-afi-writer"].update(roles=[]))
    ours(w, "lancia.sh", ok=False, says="manca il permesso di scrivere nel deposito", **on)
    w.state(lambda s: s["profiles"]["fnx-afi-writer"].update(roles=roles))
    w.state(lambda s: s["buckets"][w.bucket()].update(tags={"fnx-prova": "altro"}))
    ours(w, "lancia.sh", ok=False, says="non è di storage.sh", **on)
    w.state(lambda s: s["buckets"][w.bucket()].update(tags={"fnx-prova": "f2-exchange"}))
    assert not w.state()["machines"]
    ours(w, "lancia.sh", ok=True, says="CORSA PARTITA", **on)
    m = next(iter(w.state()["machines"].values()))
    assert m["profile"] == "fnx-afi-writer" and m["tags"]["fnx-afi"] == "chiaro" and m["tags"]["fnx-prova"] == "core-v4-sintesi", m
    assert [a["minutes"] for a in w.state()["alarms"].values()] == [1160], w.state()["alarms"]
    data = open(w.aws + "/user-data.sh").read()
    assert f" FNX_AFI=chiaro FNX_BUCKET={w.bucket()}\n" in data and "TETTO_MIN=1160" in data and len(data) < 16000, data
    names = re.findall(r"[0-9a-f]{64} (\S+);", data)
    assert len(names) == 36 and len({os.path.basename(n) for n in names}) == 36, names
    assert [n for n in names if n.startswith("lab/rtl-fpga/small-cl/aws/")] == ["lab/rtl-fpga/small-cl/aws/" + x for x in ("tetto.sh", "check_crossings.tcl", "afi_on_machine.sh", "afi_encrypt.tcl", "save_dcp.sh")]
    w.run("storage.sh", "delete", ok=False, says="esiste ancora")               # the machine that writes in the bucket is still on


def account_collect(w):
    """1.120 minutes after the start: over the old cap (1.115 with the start), under the new one."""
    w.console("FNX|INIZIO|x\nFNX|build_inizio|60min|\n")
    w.create()
    for way, forced in (("chiaro", False), ("", True)):
        extra = {"FNX_AFI": way, "FNX_BUCKET": w.bucket()} if way else {}
        ours(w, "lancia.sh", ok=True, says="CORSA PARTITA", **extra)
        w.state(lambda s: [m.update(launch=time.time() - 1120 * 60) for m in s["machines"].values() if m["state"] == "running"])
        ours(w, "raccogli.sh")
        states = [m["state"] for m in w.state()["machines"].values() if m["tags"].get("fnx-afi", "") == way]
        assert ("TERMINO COMUNQUE" in w.out) == forced and states == ["terminated" if forced else "running"], (way, states, w.out)
        assert "/lab/rtl-fpga/core-v4-shell/aws/raccogli.sh" not in w.out
        if not forced:
            w.state(lambda s: [m.update(launch=time.time() - 1176 * 60) for m in s["machines"].values()])
            ours(w, "raccogli.sh", says="oltre il tetto")
            assert machine_states(w) == {"terminated"}


def machine_states(w):
    return {m["state"] for m in w.state()["machines"].values()}


def account_image(w):
    """What becomes an image, and what never does."""
    w.create()
    b = w.bucket()
    clear = w.build(encrypt=False)
    save(w, "save", b, clear, "fnx", "unproved", "no")
    assert [k for k in w.objects() if k.endswith(".info")] == [], w.objects()
    ours(w, "make_afi.sh", ok=False, says="nessuna sintesi con i vincoli provati", FNX_CHIARO="si", FNX_FORZA="si")
    w.run("make_afi.sh", ok=False, says="il salvataggio non è finito", FNX_FORZA="si")    # not even the original command, forced
    ours(w, "storage.sh", "delete", ok=False, says="non se ne può fare un'immagine")
    save(w, "save", b, clear, "fnx", "proved", "yes", ok=False)
    assert "cifratura diversa da quella scelta" in w.out and len(w.objects()) == 1, w.out
    save(w, "save", b, clear, "fnx", "proved", "no")
    ours(w, "make_afi.sh", ok=False, says="FNX_CHIARO=si", FNX_FORZA="si")
    assert not w.state()["images"]
    w.state(lambda s: s.update(image_polls=40))
    ours(w, "make_afi.sh", ok=True, says="NON ANCORA PRONTA", FNX_CHIARO="si")
    assert "FNX_CHIARO=si; curl" in w.out and "/small-cl/aws/make_afi.sh" in w.out and "f2-exchange-prep/aws/make_afi.sh" not in w.out, w.out
    ours(w, "make_afi.sh", ok=True, says="IMMAGINE PRONTA", FNX_CHIARO="si")
    assert len(w.state()["images"]) == 1 and "/small-cl/aws/storage.sh" in w.out
    late = w.build(encrypt=False, violated=True, tag="late")
    save(w, "save", b, late, "late", "proved", "no", ok=False)
    assert "tempi violati" in w.out
    save(w, "save", b, late, "late", "unproved", "no")
    ours(w, "storage.sh", "delete", ok=False, says="/small-cl/aws/make_afi.sh")
    assert w.out.count("dcp/unproved/") == 1, w.out                             # the first one has become an image: nothing would be lost
    ours(w, "storage.sh", "delete", ok=True, says="CANCELLATO TUTTO", FNX_BUTTA_SINTESI="si")


def account_forced(w):
    """An .info written by the original save_dcp.sh, without the word on the constraints; violated timing; refused by AWS, then the encrypted copy."""
    w.create()
    b = w.bucket()
    w.save("save", b, w.build(violated=True), "fnx")
    ours(w, "make_afi.sh", ok=False, says="tempi=violated, vincoli=non provati", FNX_FORZA="si", FNX_CHIARO="si")
    w.save("save", b, w.build(tag="old"), "old")
    ours(w, "make_afi.sh", ok=False, says="tempi=met, vincoli=non provati", FNX_FORZA="si", FNX_CHIARO="si", FNX_DCP=next(k for k in w.objects() if "/old-" in k or "old-" in k and k.endswith(".tar")))
    assert not w.state()["images"]
    w.state(lambda s: s["buckets"][b].update(objects={}))
    clear = w.build(encrypt=False)
    save(w, "save", b, clear, "fnx", "proved", "no")
    save(w, "save", b, w.build(encrypt=False, tag="fnxenc"), "fnxenc", "proved", "checkpoint")
    ours(w, "make_afi.sh", ok=False, says="serve solo se AWS rifiuta l'altra")
    copy, first = (next(k for k in w.objects() if k.startswith(f"dcp/{t}-") and k.endswith(".tar")) for t in ("fnxenc", "fnx"))
    w.state(lambda s: s.update(image_result="failed"))
    ours(w, "make_afi.sh", ok=False, says="AWS NON HA FATTO L'IMMAGINE", FNX_DCP=first, FNX_CHIARO="si")
    w.state(lambda s: s.update(image_result="available"))
    ours(w, "make_afi.sh", ok=True, says="IMMAGINE PRONTA", FNX_DCP=copy)


# ---------------------------------------------------------------- without the option
def same_owner(script, args, folder):
    """The tests of the commands' owners, on the commands with the option in them, at their own place"""
    lab = tree(folder, graft=True)
    path = os.path.join(lab, "core-v4-shell", "aws", script)
    p = subprocess.run((["bash"] if script.endswith(".sh") else [sys.executable]) + [path, *args], capture_output=True, text=True, timeout=900, env={**os.environ, "TAGLIA": SHAPE})
    assert p.returncode == 0, p.stdout[-3000:] + p.stderr[-2000:]
    return p.stdout.strip().splitlines()[-1]


def same_calls(_, folder):
    """The same launch with the original commands and with the changed ones: same calls to AWS, same user data except the sha256 of the files"""
    seen = []
    for graft in (False, True):
        w = World()
        try:
            root = os.path.join(folder, str(graft))
            lab = tree(root, graft=graft)
            log = os.path.join(w.dir, "calls")
            real = w.bin + "/aws"
            os.rename(real, w.bin + "/aws_fake")
            make_commands.write(real, f'#!/bin/bash\nprintf "%s\\n" "$*" >> {log}\nexec {w.bin}/aws_fake "$@"\n')
            os.chmod(real, 0o755)
            w.console("FNX|INIZIO|x\nFNX|FINE|1min|x|righe=2|errori=0\n".replace("FNX|FINE|1min|x|righe=2|errori=0\n", ""))
            for script in ("lancia.sh", "raccogli.sh"):
                p = subprocess.run(["bash", os.path.join(lab, "core-v4-shell", "aws", script)], capture_output=True, text=True, timeout=200, env={**w.env, "FNX_LOCALE": root})
                assert script == "raccogli.sh" or p.returncode == 0, p.stdout + p.stderr
            data = re.sub(r"\b[0-9a-f]{64}\b", "SHA", open(w.aws + "/user-data.sh").read())
            seen.append((data, [re.sub(r"i-[0-9a-f]{17}", "MACHINE", x) for x in open(log).read().splitlines()]))
        finally:
            w.end()
    (data, calls), (data2, calls2) = seen
    assert data == data2, "user data"
    more = [x for x in calls2 if "fnx-afi" in x]
    assert len(more) == 1 and "Tags[?Key=='fnx-afi']" in more[0] and [x for x in calls2 if x not in more] == calls, more
    return f"{len(calls)} calls, one more to read the label"


def generated(_, folder):
    p = subprocess.run([sys.executable, os.path.join(OURS, "make_commands.py"), "--check"], capture_output=True, text=True)
    assert p.returncode == 0, p.stdout
    # afi_on_machine.sh is written by hand: a clock with another name there, and an error in its report would not stop the image
    read = lambda *f: open(os.path.join(LAB, *f)).read()                       # noqa: E731
    clock = re.search(r"^CLOCK = '(\w+)'", read("core-v4-shell", "aws", "make_clock.py"), re.M)[1]
    looked = re.search(r"rapporti_errore\\\|\(([^)]*)\)", read("small-cl", "aws", "afi_on_machine.sh"))[1].split("|")
    assert {clock, "clk_main_a0"} <= set(looked) and not [x for x in looked if x.endswith("clk_core") and x != clock], (clock, looked)
    return p.stdout.strip()


def in_folder(f, *args):
    with tempfile.TemporaryDirectory(prefix="small-cmd-") as d:
        return f(*args, d)


def in_world(f):
    w = World()
    try:
        return f(w)
    finally:
        w.end()


def main():
    names = sys.argv[1:]
    groups = [n for n in names if n in ("machine", "account", "same")] or (["machine", "account", "same"] if not names else [])
    jobs = {("machine", c): (in_folder, machine, c) for c in CASES}
    jobs.update({("account", k[8:]): (in_world, f) for k, f in list(globals().items()) if k.startswith("account_")})
    jobs.update({("same", "calls"): (in_folder, same_calls, None), ("same", "generated"): (in_folder, generated, None)})
    for script, args in (("test_macchina.sh", ["passa", "violata", "vincoli"]), ("test_macchina.sh", ["tempi", "rotta", "file", "sha"]), ("test_macchina.sh", ["rapporti_tempo", "fino_opt", "py_dnf", "ip_assenti"]),
                         ("test_aws_finto.sh", []), ("test_collect.py", [])):
        jobs["same", script.split(".")[0] + ("_" + args[0] if args else "")] = (in_folder, same_owner, script, args)
    jobs = {k: j for k, j in jobs.items() if k[0] in groups or k[1] in names}
    failed = 0
    with concurrent.futures.ThreadPoolExecutor(int(os.environ.get("JOBS", "4"))) as pool:
        work = {pool.submit(*j): k for k, j in jobs.items()}
        for f in concurrent.futures.as_completed(work):
            e = f.exception()
            failed += bool(e)
            print(("FAILED " if e else "ok ") + " ".join(work[f]) + (f": {type(e).__name__}: {e}" if e else f" {f.result() or ''}"), flush=True)
    print(f"{len(jobs)} tests, {failed} failed")
    sys.exit(bool(failed) or not jobs)


if __name__ == "__main__":
    main()
