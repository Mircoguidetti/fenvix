# Joins the chip (FnxTop of uvm-reference-bench) and pk_logic of uvm-packets in one module, PkTop. Usage: python3 pk_top.py CORES > pktop.sv
import sys
T=int(sys.argv[1])
A={'mem':31,'mmio':30}
L=[]; w=L.append
host_in="input [7:0] agents, input [31:0] limit, input draining, input ack, input hw_we, input hw_mmio, input [1:0] hw_what, input [13:0] hw_addr, input [63:0] hw_data, input [7:0] hr_agent, input [9:0] hr_addr"
host_out="output stop, output idle, output stub_done, output [31:0] cycle, output [31:0] stub_code, output [63:0] hr_data, output [95:0] hr_head"
w(f"module PkTop(input clock, input reset, {host_in}, {host_out});")
for k in range(T): w(f"  wire [434:0] t{k};")
for b in A:
  w(f"  wire {b}_a_valid,{b}_a_corrupt,{b}_d_ready,{b}_a_ready,{b}_d_valid; wire [2:0] {b}_a_opcode,{b}_a_param,{b}_a_size,{b}_d_opcode,{b}_d_size; wire [3:0] {b}_a_source,{b}_d_source; wire [{A[b]}:0] {b}_a_address; wire [7:0] {b}_a_mask; wire [63:0] {b}_a_data;")
w("  wire [63:0] mem_d_data;")
p=[f".tile{k}_tl(t{k})" for k in range(T)]+[".clock(clock)",".reset(reset)"]
for b,h in A.items():
  P=f"{b}_tl_0_"
  p+= [f".{P}a_ready({b}_a_ready)",f".{P}a_valid({b}_a_valid)",f".{P}d_ready({b}_d_ready)",f".{P}d_valid({b}_d_valid)"]
  p+= [f".{P}a_bits_{f}({b}_a_{f}{'[%d:0]'%h if f=='address' else ''})" for f in "opcode param size source address mask data corrupt".split()]
  p+= [f".{P}d_bits_{f}({b}_d_{f})" for f in "opcode size source".split()]
  p+= [f".{P}d_bits_param(2'b0)",f".{P}d_bits_sink(1'b0)",f".{P}d_bits_denied(1'b0)",f".{P}d_bits_corrupt(1'b0)",f".{P}d_bits_data({'mem_d_data' if b=='mem' else chr(54)+chr(52)+chr(39)+'b0'})"]
w("  FnxTop dut("+",\n    ".join(p)+");")
q=[f".tile{k}(t{k})" for k in range(T)]+[f".{n}({n})" for n in "clock reset agents limit draining ack hw_we hw_mmio hw_what hw_addr hw_data hr_agent hr_addr stop idle stub_done cycle stub_code hr_data hr_head mem_d_data".split()]
q+=[f".cores(8'd{T})",".max_open(32'd100000)",".window(32'd50000)"]
for b in A: q+=[f".{b}_{n}("+("{1'b0, mmio_a_address}" if (b,n)==('mmio','a_address') else f"{b}_{n}")+")" for n in "a_valid a_corrupt d_ready a_opcode a_param a_size a_source a_address a_mask a_data a_ready d_valid d_opcode d_size d_source".split()]
w("  pk_logic u_logic("+",\n    ".join(q)+");\nendmodule")
print("\n".join(L))
