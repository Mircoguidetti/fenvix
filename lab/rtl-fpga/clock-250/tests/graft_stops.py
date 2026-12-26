#!/usr/bin/env python3
"""graft.py does all its work or writes nothing: in a copy of the repository, one thing at a time that does not fit, a signal while it writes, then the good one, then a second graft on top.   graft_stops.py"""
import hashlib
import os
import signal
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
SPOILED = {                                                          # what: (file, text, new text)
    'the collection has changed': ('core-v4/rtl/fnx4_raccolta.sv', 'module fnx4_raccolta', '// other\nmodule fnx4_raccolta'),
    'the node has changed': ('fase3/rtl/fnx_nodo.sv', 'module fnx_nodo', '// other\nmodule fnx_nodo'),
    'a fault has another text': ('core-v4/guasti4.py', 'cr_lotto <= d_capo[cc[LB-1:0]][23:8]"', 'cr_lotto  <= d_capo[cc[LB-1:0]][23:8]"'),
    'a line that the bridge changes, in the file it comes from': ('fase3/rtl/fnx_cl.sv', 'p_strb <= pcis_wstrb;', 'p_strb  <= pcis_wstrb;'),
    'the bridge is not the one of its program': ('core-v4-shell/rtl/fnx4_cl.sv', 'module fnx_cl ', '// other\nmodule fnx_cl '),
    'a file of the circuit is not the one of the last tests': ('core-v4/rtl/fnx4_alu.sv', 'module ', '// other\nmodule '),
    'the list of the circuit has one more file': ('core-v4-shell/sorgenti.txt', '\nlab/rtl-fpga/core-v4/rtl/fnx4_alu.sv\n', '\nlab/rtl-fpga/core-v4/rtl/fnx4_alu.sv\nlab/rtl-fpga/core-v4/rtl/fnx4_new.sv\n'),
    'another program that makes the bridge': ('clock-250/make_bridge.py', 'import ', '# other\nimport '),
    'it stops when everything is already written': ('cl-v4-exchange/make_rtl.py', "if __name__ == '__main__':\n", "if __name__ == '__main__':\n    raise SystemExit('on purpose')\n"),
    'the list of the exchange cannot be read': ('cl-v4-exchange/sources.txt', '# ', '<<<<<<< HEAD\n# '),
}


def state(tree):
    out = {}
    for d, _, files in os.walk(tree):
        for f in files:
            with open(os.path.join(d, f), 'rb') as g:
                out[os.path.relpath(os.path.join(d, f), tree)] = hashlib.sha256(g.read()).hexdigest()
    return out


def main():
    good = True
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
    with tempfile.TemporaryDirectory(prefix='graft-') as tree:
        subprocess.run([sys.executable, os.path.join(HERE, '..', 'stages_copy.py'), tree, '--keep-stages'], check=True, stdout=subprocess.DEVNULL, env=env)
        lab = os.path.join(tree, 'lab', 'rtl-fpga')

        def graft():
            before = state(lab)
            r = subprocess.run([sys.executable, os.path.join(HERE, '..', 'graft.py'), tree], capture_output=True, text=True, env=env)
            after = state(lab)
            return r.returncode, sorted(f for f in before.keys() | after.keys() if before.get(f) != after.get(f)), (r.stderr or r.stdout).strip().splitlines()

        def say(ok, what, note):
            nonlocal good
            good &= ok
            print('ok   ' if ok else 'WRONG', f'{what}: {note}', flush=True)

        for what, (name, old, new) in SPOILED.items():
            path = os.path.join(lab, name)
            with open(path, encoding='utf-8') as f:
                text = f.read()
            assert old in text, (name, old)
            with open(path, 'w', encoding='utf-8') as f:
                f.write(text.replace(old, new, 1) if name != 'fase3/rtl/fnx_cl.sv' else text.replace(old, new))
            if name == 'fase3/rtl/fnx_cl.sv':                        # the change is taken in, as whoever makes it would do: only its shorter paths do not fit any more
                subprocess.run([sys.executable, os.path.join(lab, 'core-v4-shell', 'fai_ponte.py')], check=True, stdout=subprocess.DEVNULL, env=env)
            code, changed, said = graft()
            first = 'stopped half way: every file is again as it was' if name == 'cl-v4-exchange/make_rtl.py' else 'nothing written.'
            say(code != 0 and not changed and len(said) > 1 and first in said[:2], what, f'stops, {len(changed)} files changed. {" ".join(said)[:170]}')
            with open(path, 'w', encoding='utf-8') as f:
                f.write(text)
            if name == 'fase3/rtl/fnx_cl.sv':
                subprocess.run([sys.executable, os.path.join(lab, 'core-v4-shell', 'fai_ponte.py')], check=True, stdout=subprocess.DEVNULL, env=env)
        path, mark = os.path.join(lab, 'cl-v4-exchange', 'make_rtl.py'), os.path.join(tree, 'waiting')            # the last program waits: by then ten files are written
        with open(path, encoding='utf-8') as f:
            text = f.read()
        with open(path, 'w', encoding='utf-8') as f:
            f.write(text.replace("if __name__ == '__main__':\n", f"if __name__ == '__main__':\n    import time\n    open({mark!r}, 'w').close()\n    time.sleep(0.5)\n"))
        before = state(lab)
        for name in 'SIGHUP', 'SIGINT', 'SIGTERM':
            for group, times in (0, 1), (0, 3000), (1, 1):           # to the program alone, again and again until it ends, and to it with its children, as a terminal does
                p = subprocess.Popen([sys.executable, os.path.join(HERE, '..', 'graft.py'), tree], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True, env=env, start_new_session=True)
                while not os.path.exists(mark) and p.poll() is None:
                    time.sleep(0.05)
                half = sum(before[f] != h for f, h in state(lab).items())
                for _ in range(times):
                    try:
                        (os.killpg if group else os.kill)(p.pid, getattr(signal, name))
                    except ProcessLookupError:                       # it has ended: what it left is looked at below
                        break
                    if times > 1:
                        time.sleep(0.0003)
                        if p.poll() is not None:
                            break
                said = p.communicate(timeout=60)[1]
                left = sum(before[f] != h for f, h in state(lab).items())
                if os.path.exists(mark):
                    os.remove(mark)
                say(half == 10 and left == 0 and p.returncode != 0 and 'every file is again as it was' in said, f'{name}{", again and again" * (times > 1)}{", with its children" * group}',
                    f'{half} files already written, {left} left changed, code {p.returncode}')
        with open(path, 'w', encoding='utf-8') as f:
            f.write(text)
        code, changed, said = graft()
        say(code == 0 and len(changed) == 11, 'nothing spoiled', f'{len(changed)} files written {"" if code == 0 else said[-3:]}')
        code, changed, said = graft()
        say(code != 0 and not changed and 'already the new one' in ' '.join(said), 'a second graft', f'stops, {len(changed)} files written')
    print('ALL AS IT SHOULD BE' if good else 'NOT PASSED')
    return not good


if __name__ == '__main__':
    sys.exit(main())
