// Random values on every input of FnxTop, the same for every build with the same +SEED and +MODE (own generator, not $urandom).
//   +MODE=0  every bit random at every cycle, reset in 2% of the cycles
//   +MODE=1  every bit random, reset only at the start
//   +MODE=2  the bench answers the requests of the chip as the two buses want: it gives random instructions (loads, stores, atomics,
//            sums, products; no jumps) on 48 blocks of 64 bytes that the six cores share, 24 for each of 2 places of their caches: more than the
//            caches of the cores and the L2 can hold there, so blocks go from core to core, back to the L2 and back to memory
// Inputs change 1 ns after the edge. +CYCLES=n. fault_sel, where there is one, is +FAULT=n and not random.
`timescale 1ns/1ps
module tb;
  bit clock;
  always #5 clock = ~clock;
`include "rnd_decl.svh"
`include "rnd_set.svh"
  FnxTop dut (.*);
  int seed = 1, mode = 0, cycles = 1000, n = 0;
  longint unsigned s;
  function automatic longint unsigned next();
    s ^= s << 13; s ^= s >> 7; s ^= s << 17;
    return s * 64'h2545f4914f6cdd1d;
  endfunction
  function automatic logic [IN_BITS-1:0] bits();
    logic [IN_BITS-1:0] x;
    for (int i = 0; i < IN_BITS; i++) begin longint unsigned r = next(); x[i] = r[40]; end
    return x;
  endfunction
  // MODE 2: the request being answered on each bus, and how many beats are left
  typedef struct { bit open; bit put; bit [2:0] size; bit [3:0] source; bit [31:0] address; int put_left; int left; } bus_t;
  bus_t m, p;
  function automatic int beats(bit [2:0] size); return size > 3 ? 1 << (size - 3) : 1; endfunction
  function automatic void step(ref bus_t b, input bit a_fire, input bit [2:0] op, input bit [2:0] size, input bit [3:0] source, input bit [31:0] address, input bit d_fire);
    if (d_fire && b.open) begin b.left--; if (b.left == 0) b.open = 0; end
    if (a_fire) begin
      if (b.put_left == 0) begin b.put = op != 4; b.size = size; b.source = source; b.address = address; b.put_left = b.put ? beats(size) : 1; end
      b.put_left--;
      if (b.put_left == 0) begin b.open = 1; b.left = b.put ? 1 : beats(size); end
    end
  endfunction
  // one instruction. x2 holds the start of memory, x3 32 to 124 KiB (inside the 128 KiB of the chip, after the program), x4 the start of mmio, x5-x8 are x2 + x3;
  // no other instruction writes them. The rest is data
  function automatic bit [31:0] instruction();
    longint unsigned q = next();
    bit [4:0] rd = 5'd9 + 5'(q[20:17]), rs = 5'd9 + 5'(q[24:21]), base = 5'd5 + 5'(q[26:25]);
    bit [11:0] imm = {1'b0, {4{q[30]}}, 1'b0, q[29:27], 3'b0};      // the second place is also where fault 3 is
    if (q[46:43] == 0) return q[47] ? {5'd0, q[28:27], rs, 5'd4, 3'd3, q[31:30], 3'd0, 7'h23} : {4'd0, q[31:27], 3'd0, 5'd4, 3'd3, rd, 7'h03};   // on mmio
    case (q[42:40])
      0, 1: return {imm, base, 3'd3, rd, 7'h03};
      2, 3: return {imm[11:5], rs, base, 3'd3, imm[4:0], 7'h23};
      4: return {7'h0, rs, base, 3'd3, rd, 7'h2f};
      5: return {7'h1, rs, rd, 3'd0, rd, 7'h33};
      default: return {7'h0, rs, rd, 3'd0, rd, 7'h33};
    endcase
  endfunction
  function automatic bit [63:0] answer(bit [31:0] address);
    longint unsigned q = next();
    bit [31:0] low = instruction(), high = instruction();
    case (address)      // the first ones, before any use of x2-x8
      32'h8000_0000: {high, low} = {32'h01f1_1113, 32'h0010_0113};       // x2 = 1; x2 = x2 << 31
      32'h8000_0008: {high, low} = {32'h6000_0237, 32'h0001_01b7};       // x3 = 64 KiB; x4 = mmio
      32'h8000_0010: {high, low} = {32'h0031_0333, 32'h0031_02b3};       // x5 = x6 = x2 + x3
      32'h8000_0018: {high, low} = {32'h0031_0433, 32'h0031_03b3};       // x7 = x8 = x2 + x3
      default:
        if (q[40]) low = q[41] ? {15'h0, q[46:45] == 0 ? 2'd2 : q[46:45], q[44:42], 5'd3, 7'h37} : {7'd0, 5'd3, 5'd2, 3'd0, 5'd5 + 5'(q[47:46]), 7'h33};
    endcase
    return {high, low};
  endfunction
  int fault = 0;
`ifdef FAULTY_CHIP
`include "out_bits.svh"
  longint unsigned acts = 0;     // from the outputs only: it is the one of fault 0 if a fault never acts (the fingerprint has fault_sel in it)
`endif
  longint unsigned r;
  initial begin
    void'($value$plusargs("SEED=%d", seed)); void'($value$plusargs("MODE=%d", mode)); void'($value$plusargs("CYCLES=%d", cycles));
    void'($value$plusargs("FAULT=%d", fault));
    s = 64'h9e3779b97f4a7c15 * (64'(seed) + 1);
    reset = 1;
    `SET_INPUTS(bits());
`ifdef FAULTY_CHIP
    fault_sel = 3'(fault);
`endif
    forever begin
      @(posedge clock);
      step(m, mem_tl_0_a_valid & mem_tl_0_a_ready & ~reset, mem_tl_0_a_bits_opcode, mem_tl_0_a_bits_size, mem_tl_0_a_bits_source, mem_tl_0_a_bits_address,
           mem_tl_0_d_valid & mem_tl_0_d_ready & ~reset);
      step(p, mmio_tl_0_a_valid & mmio_tl_0_a_ready & ~reset, mmio_tl_0_a_bits_opcode, mmio_tl_0_a_bits_size, mmio_tl_0_a_bits_source, 32'(mmio_tl_0_a_bits_address),
           mmio_tl_0_d_valid & mmio_tl_0_d_ready & ~reset);
      n++;
`ifdef FAULTY_CHIP
      for (int i = 0; i < OUT_BITS; i += 64) acts = (acts ^ 64'(outputs >> i)) * 64'h9e3779b97f4a7c15;
`endif
      #1;
      if (n == cycles) begin
`ifdef FAULTY_CHIP
        $display("OUTPUTS %016x", acts);
`endif
        $display("RANDOM seed %0d mode %0d finished after %0d cycles", seed, mode, n); $finish; end
      r = next();
      reset = n < 20 || (mode == 0 && r[40:34] < 3);
      `SET_INPUTS(bits());
`ifdef FAULTY_CHIP
      fault_sel = 3'(fault);
`endif
      if (mode == 2) begin
        mem_tl_0_a_ready = !m.open && !reset; mem_tl_0_d_valid = m.open; mem_tl_0_d_bits_opcode = m.put ? 0 : 1; mem_tl_0_d_bits_size = m.size;
        mem_tl_0_d_bits_source = m.source; mem_tl_0_d_bits_data = answer(m.address + 32'(8 * (beats(m.size) - m.left)));
        {mem_tl_0_d_bits_param, mem_tl_0_d_bits_sink, mem_tl_0_d_bits_denied, mem_tl_0_d_bits_corrupt} = 0;
        mmio_tl_0_a_ready = !p.open && !reset; mmio_tl_0_d_valid = p.open; mmio_tl_0_d_bits_opcode = p.put ? 0 : 1; mmio_tl_0_d_bits_size = p.size;
        mmio_tl_0_d_bits_source = p.source; {mmio_tl_0_d_bits_param, mmio_tl_0_d_bits_sink, mmio_tl_0_d_bits_denied, mmio_tl_0_d_bits_corrupt} = 0;
      end
    end
  end
endmodule
