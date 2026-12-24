#!/usr/bin/env python3
"""One fault at a time in our files: at least one test must notice.   run_faults.py [--processes 4] [number ...]
Writes results/faults.txt when it does them all. Each fault: a copy of rtl/ and host/, one text changed (it must be there exactly once), the
quick tests of the listed groups until one fails. A copy that no longer builds does not count as seen. The faults of prepare_machine.sh and of
the checks that need real huge pages are in tests/huge_pages.sh."""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
T, S, W, C = 'rtl/exchange_ocl_tap.sv', 'rtl/exchange_skid.sv', 'rtl/exchange_shell.sv', 'host/exchange_platform.c'
FAULTS = [
    # the tap on the OCL
    (T, 'tap', 'm_awaddr[31:9] == BASE[31:9]', 'm_awaddr[31:10] == BASE[31:10]', 'writes at 0x000-0x1FF taken from the CL'),
    (T, 'tap', 'm_araddr[31:9] == BASE[31:9]', 'm_araddr[30:9] == BASE[30:9]', 'the top bit of the address ignored'),
    (T, 'tap', 'st <= m_wstrb == 4\'hF ? OWN : ANSWER_WRITE;', 'st <= OWN;', 'a partial write goes through'),
    (T, 'tap', 'wire    read_goes = ar_here && ahead == 2\'d0;', 'wire    read_goes = ar_here && !aw_here && !w_here && !s_awvalid && !s_wvalid;', 'writes always first: a read can wait forever'),
    (T, 'tap', "+ 2'(write_two)", '', 'the write held by the shell is overtaken by a read'),
    (T, 'tap', "2'(write_one)", "2'(aw_here && w_here)", 'half a write is overtaken by a read'),
    (T, 'tap', " - 2'(write_ends)", '', 'a write that is ending counted twice: the read waits for one that does not exist'),
    (T, 'tap', 'if (write_ends && ahead', 'if (ahead', 'the count goes down without a write ending'),
    (T, 'tap', 's_bresp <= m_bresp;', '', "the CL's BRESP lost"),
    (T, 'tap', 's_rresp <= m_rresp;', '', "the CL's RRESP lost"),
    (T, 'tap', "s_bresp <= 2'b00;", '', 'BRESP of the access before'),
    (T, 'tap', "s_rresp <= 2'b00;", '', 'RRESP of the access before'),
    (T, 'tap', 'OWN: st <= c_we ? ANSWER_WRITE : OWN_DATA;', 'OWN: begin st <= c_we ? ANSWER_WRITE : ANSWER_READ; s_rdata <= c_rd; end', 'the register read one cycle too early'),
    (T, 'tap', 'if (m_awready) m_awvalid', 'if (1\'b1) m_awvalid', 'AWVALID to the CL does not wait'),
    (T, 'tap', 'if (m_wready) m_wvalid', 'if (1\'b1) m_wvalid', 'WVALID to the CL does not wait'),
    (T, 'tap', 'if (m_arready) m_arvalid', 'if (1\'b1) m_arvalid', 'ARVALID to the CL does not wait'),
    (T, 'tap', 'ANSWER_WRITE: if (s_bready) begin', 'ANSWER_WRITE: begin', 'BVALID does not wait'),
    (T, 'tap', 'ANSWER_READ: if (s_rready) begin', 'ANSWER_READ: begin', 'RVALID does not wait'),
    (T, 'tap', 's_awready = !aw_here && !rst;', 's_awready = !aw_here;', 'addresses taken during reset'),
    (T, 'tap', 'assign c_req     = st == OWN;', 'assign c_req     = st == OWN || st == OWN_DATA;', 'a register read twice'),
    (T, 'tap', 'c_addr <= m_araddr[8:2];', 'c_addr <= m_araddr[7:1];', 'wrong register read'),
    # the slice
    (S, 'skid', 'm_valid <= spare_v || enters;', 'm_valid <= spare_v;', 'a beat lost'),
    (S, 'skid', 'spare_v ? spare : s_data;', 's_data;', 'the spare beat lost'),
    (S, 'skid', 'if (leaves) m_data', 'if (1\'b1) m_data', 'the output changes while it waits'),
    (S, 'skid', "spare_v <= 1'b1; s_ready <= 1'b0;", "spare_v <= 1'b1; s_ready <= 1'b1;", 'a third beat accepted'),
    (S, 'skid', "wire          leaves = !m_valid || m_ready;", "wire          leaves = !m_valid;", 'one beat every two cycles'),
    (S, 'skid', "m_valid <= 1'b0; spare_v <= 1'b0; s_ready <= 1'b1;\n    end", "m_valid <= 1'b0; spare_v <= 1'b0; s_ready <= 1'b0;\n    end", 'not ready out of reset'),
    # the wrapper
    (W, 'bench', "parameter logic [31:0] BASE = 32'h200,", "parameter logic [31:0] BASE = 32'h400,", 'registers in another place'),
    (W, 'bench', '.s_data({m_awid, m_awaddr, m_awlen, m_awsize, m_awburst})', '.s_data({m_awid, m_awaddr, m_awlen, m_awburst, m_awsize})', 'fields of AW exchanged'),
    (W, 'bench', '.s_data({m_arid, m_araddr, m_arlen, m_arsize, m_arburst})', '.s_data({m_arid, m_araddr, m_arlen, m_arburst, m_arsize})', 'fields of AR exchanged'),
    (W, 'bench', '.m_data({m_rid, m_rdata, m_rresp, m_rlast})', '.m_data({m_rid, m_rdata, m_rlast, m_rresp})', 'fields of R exchanged'),
    (W, 'bench', '.s_data({sh_cl_pcim_bid, sh_cl_pcim_bresp})', ".s_data({sh_cl_pcim_bid, 2'b00})", 'BRESP does not reach the exchange'),
    (W, 'bench', "sh_cl_pcim_rresp, sh_cl_pcim_rlast})", "2'b00, sh_cl_pcim_rlast})", 'RRESP does not reach the exchange'),
    (W, 'bench', '.s_data({m_wdata, m_wstrb, m_wlast})', ".s_data({m_wdata, 64'hFFFF_FFFF_FFFF_FFFF, m_wlast})", 'WSTRB always full'),
    (W, 'bench', "assign cl_sh_pcim_awuser = '0;", "assign cl_sh_pcim_awuser = 55'(m_awvalid);", 'a signal tied to 0 moves'),
    (W, 'bench', 'fnxs_exchange #(.POS0(POS0)) exchange', 'fnxs_exchange exchange', 'POS0 does not get there'),
    (W, 'cl', '.m_awaddr(ocl_awaddr)', '.m_awaddr({ocl_awaddr[0], ocl_awaddr[31:1]})', 'write addresses to the CL moved by one wire'),
    (W, 'cl', '.m_araddr(ocl_araddr)', '.m_araddr({ocl_araddr[0], ocl_araddr[31:1]})', 'read addresses to the CL moved by one wire'),
    (W, 'cl', '.m_bresp(ocl_bresp)', '.m_bresp(ocl_rresp)', 'BRESP of the CL taken from RRESP'),
    (W, 'cl', '.m_rresp(ocl_rresp)', '.m_rresp(ocl_bresp)', 'RRESP of the CL taken from BRESP'),
    (W, 'cl', '.s_bready(ocl_cl_bready)', '.s_bready(ocl_cl_rready)', 'BREADY of the shell taken from RREADY'),
    (W, 'cl', '.s_rready(ocl_cl_rready)', '.s_rready(ocl_cl_bready)', 'RREADY of the shell taken from BREADY'),
    (W, 'cl', '.s_wstrb(ocl_cl_wstrb)', ".s_wstrb({ocl_cl_wstrb[0], ocl_cl_wstrb[3:1]})", 'WSTRB of the shell moved by one wire'),
    (W, 'cl', '.m_wstrb(ocl_wstrb)', '.m_wstrb({ocl_wstrb[0], ocl_wstrb[3:1]})', 'WSTRB to the CL moved by one wire'),
    (W, 'cl', '.m_rdata(ocl_rdata)', ".m_rdata('0)", 'the data of the CL lost'),
    (W, 'lint', 'output logic [54:0]  cl_sh_pcim_awuser', 'output logic [53:0]  cl_sh_pcim_awuser', 'a port narrower than the one of AWS'),
    # the host part
    (C, 'host', 'return 0xFFFFFFFFu;  ', 'return 2;  ', 'an unreadable register looks like "stopped"'),
    (C, 'host', 'if (reg == FNXS_R_COMMAND) (void)read_register(ctx, fpga, FNXS_R_ID);', '', 'no read after on and off'),
    (C, 'host', '== EINTR) {}', '== -1) {}', 'a signal cuts a wait short'),
    (C, 'host', '(long)(us % 1000000) * 1000;', '(long)(us % 1000000) * 100;', 'waits ten times too short'),
    (C, 'host', 't.tv_sec += us / 1000000 +', 't.tv_sec +=', 'the whole seconds of a wait lost'),
    (C, 'host', 'c[0] = (uint8_t)(c[0] | bits);', 'c[0] = (uint8_t)bits;', 'the other bits of the command register cleared'),
    (C, 'host', '&& pread(fd, c, 2, PCI_COMMAND) == 2 && (c[0] & bits) == bits;', ';', 'the command register not read back'),
    (C, 'host', 'if (enable_command_bits(m, pci_dir, &info.spec.map[FPGA_APP_PF], PCI_COMMAND_MEMORY, slot)) return -1;', 'if (enable_command_bits(m, pci_dir, &info.spec.map[FPGA_APP_PF], 0, slot)) return -1;', 'memory bit left off'),
    (C, 'host', 'for (int i = 0; i < m->host.n; i++) if (enable_command_bits', 'for (int i = 1; i < m->host.n; i++) if (enable_command_bits', 'bus master left off on the first FPGA'),
    (C, 'host', 'for (int i = 0; i < m->host.n; i++) if (enable_command_bits', 'for (int i = 0; i < m->host.all; i++) if (enable_command_bits', 'bus master on where it is not needed'),
    (C, 'host', 'if (info.status == FPGA_STATUS_CLEARED) continue;', '', 'a cleared slot is an error'),
    (C, 'host', 'if (info.status != FPGA_STATUS_LOADED)\n', 'if (info.status == FPGA_STATUS_BUSY)\n', 'only "busy" is an error'),
    (C, 'host', 'if ((r = fpga_mgmt_describe_local_image(slot, &info, 0)) != 0)\n', 'if ((r = fpga_mgmt_describe_local_image(slot, &info, 0)) > 100)\n', 'a slot that cannot be read is skipped'),
    (C, 'host', '    if (!g->domain && !g->bus && !g->dev && !g->func) break;', '    if (g->domain == 77) break;', 'empty slots asked for their state'),
    (C, 'host', '|| id == 0xFFFFFFFFu) {', ') {', 'an FPGA that reads all ones is skipped'),
    (C, 'host', '{ fpga_pci_detach(bar); continue; }', 'continue;', 'a BAR handle lost at each AFI without the exchange'),
    (C, 'host', 'if (c->machine_fpgas && present != c->machine_fpgas)', 'if (0)', 'an FPGA gone from the bus goes unsaid'),
    (C, 'host', 'if (m->attached < c->fpgas)', 'if (0)', 'fewer FPGAs than asked for: another error'),
    (C, 'host', '  (void)fpga_mgmt_close();\n  return r;', '  return r;', 'the handles of fpga_mgmt never given back'),
    (C, 'host', ' || fs.f_type != HUGETLBFS_MAGIC', '', 'any file system will do'),
    (C, 'host', ' || fs.f_bsize != XS_PAGE', '', 'any page size will do'),
    (C, 'host', 'if (st.st_size != 0 && st.st_size != XS_PAGE)', 'if (0)', 'a file of another size'),
    (C, 'host', 'if (pa == 0 || pa % XS_PAGE != 0)', 'if (pa % XS_PAGE != 0)', 'address 0 accepted'),
    (C, 'host', 'if (pa == 0 || pa % XS_PAGE != 0)', 'if (pa == 0)', 'an address in the middle of a page accepted'),
    (C, 'host', '"%s/ring-%d", dir, m->slot[reader]);', '"%s/ring-%d", dir, reader);', 'files named after the place in the list'),
    (C, 'host', 'prefer_node(m->wanted_node[reader], &caller);', 'prefer_node(-1, &caller);', 'rings on any node'),
    (C, 'host', '  put_back(&caller);\n  return r;', '  return r;', 'the memory policy of the program changed for good'),
    (C, 'host', 'MPOL_F_NODE | MPOL_F_ADDR', 'MPOL_F_ADDR', 'the policy of a page read in place of its node'),
    (C, 'host', '= m->wanted_node[i] = m->node[i] = -1;', '= m->wanted_node[i] = -1;', 'an unknown node looks like a known one'),
    (C, 'host', '{ put_back(caller); return; }', '{ if (node > 900) put_back(caller); return; }', 'an unknown node gets the node of the FPGA before'),
    (C, 'host', '  m->host.phys[reader] = pa;\n', '  m->host.phys[reader] = m->va[reader];\n', 'a virtual address given to the FPGA'),
    (C, 'host', 'if (m->va[i]) (void)fpga_dma_mem_unmap(&m->va[i], XS_PAGE);', '', 'the rings stay mapped'),
    (C, 'host', 'if (m->ring_fd[i] >= 0) close(m->ring_fd[i]);', '', 'the ring files stay open'),
    (C, 'host', '  (void)fpga_mgmt_close();\n  int r = list_fpgas', '  int r = list_fpgas', 'the handles the caller had in fpga_mgmt are lost'),
    (C, 'host', '  if (p->saved) (void)syscall', '  (void)syscall', 'a policy that could not be read is put back'),
    (C, 'host', 'while (m->attached > 0) fpga_pci_detach', 'if (m->attached > 0) fpga_pci_detach', 'only one BAR given back'),
    (C, 'host', '  m->host.n = m->host.all = 0;', '  ', 'a closed machine can be turned on'),
    (C, 'host', '  if (m->lock_fd >= 0) close(m->lock_fd);\n', '', 'the lock is never given back'),
    (C, 'host', 'if (flock(m->lock_fd, LOCK_EX | LOCK_NB) != 0)', 'if (0)', 'two programs at once'),
    (C, 'host', '  m->host.all = m->attached;', '  m->host.all = c->fpgas;', 'an FPGA left on by another program stays on'),
    (C, 'host', '  if (stop_all(m)) return -1;\n', '', 'files opened with the FPGAs on'),
    (C, 'host', '  if (stop_all(m)) return -1;\n', '  (void)stop_all(m);\n', 'an FPGA that does not stop is ignored'),
    (C, 'host', '  if (m->attached > 0) r = stop_all(m);\n', '', 'xs_close leaves the FPGAs on'),
    (C, 'host', 'if (fnxs_status(&m->host, i) != FNXS_STOPPED) len +=', 'len +=', 'the error names every slot'),
    (C, 'host', '|| a > XS_MAX_A)', '|| a > 15)', 'rings that need two pages accepted'),
]


def one(job):
    n, (path, group, old, new, name), build = job
    d = os.path.join(build, str(n))
    shutil.rmtree(d, ignore_errors=True)
    for x in ('rtl', 'host'):
        shutil.copytree(os.path.join(HERE, x), os.path.join(d, 'exchange-shell', x))
    os.symlink(os.path.join(HERE, '..', 'scambio-pcim'), os.path.join(d, 'scambio-pcim'))
    p = os.path.join(d, 'exchange-shell', path)
    text = open(p).read()
    if text.count(old) != 1:
        return n, False, f'the text to change is there {text.count(old)} times'
    open(p, 'w').write(text.replace(old, new))
    env = dict(os.environ, XS_RTL=os.path.join(d, 'exchange-shell', 'rtl'), XS_HOST=os.path.join(d, 'exchange-shell', 'host'), XS_BUILD=os.path.join(d, 'build'))
    try:
        r = subprocess.run([sys.executable, os.path.join(HERE, 'run_tests.py'), '--quick', '--first', '--processes', '2', group], capture_output=True, text=True, env=env, timeout=900)
    except subprocess.TimeoutExpired:
        return n, False, 'the tests never end'
    shutil.rmtree(d, ignore_errors=True)
    first = next((x for x in r.stdout.splitlines() if x.startswith('FAIL')), '')
    if r.returncode == 0:
        return n, False, 'every test passes'
    if not first or 'build of' in first or 'link' in first.split(':')[1]:
        return n, False, 'it does not build: ' + (r.stderr + r.stdout)[-300:]
    return n, True, re.sub(r'\s+', ' ', first)[5:240]


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('numbers', nargs='*', type=int)
    a = p.parse_args()
    t0, lines, unseen = time.time(), [], 0
    jobs = [(i, f) for i, f in enumerate(FAULTS, 1) if not a.numbers or i in a.numbers]
    os.makedirs(os.environ.get('XS_BUILD', '/tmp'), exist_ok=True)
    with tempfile.TemporaryDirectory(dir=os.environ.get('XS_BUILD')) as build, concurrent.futures.ThreadPoolExecutor(a.processes) as e:
        for n, seen, why in e.map(one, [(i, f, build) for i, f in jobs]):
            unseen += not seen
            path, group, _o, _n, name = FAULTS[n - 1]
            lines.append(f'{"seen  " if seen else "UNSEEN"} {n:3} {os.path.basename(path)}, {group}: {name}  <- {why}')
            print(lines[-1], flush=True)
    lines.append(f'{len(jobs) - unseen} faults seen of {len(jobs)}, {time.time() - t0:.0f} s with {a.processes} processes')
    print(lines[-1])
    if not a.numbers:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        open(os.path.join(HERE, 'results', 'faults.txt'), 'w').write('\n'.join(lines) + '\n')
    return unseen != 0


if __name__ == '__main__':
    raise SystemExit(main())
