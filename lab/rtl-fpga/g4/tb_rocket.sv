// G4: bench of the two Rockets of phase 1 with their buses on the ports (FnxRocketPorte.scala). The same bench runs with
// the chip and with the generated wrapper. It has the memories outside the chip (AXI4, with random waits), it reads and
// writes the chip from the front port, it changes the interrupts, and it gives a second reset after the first run of the
// test program (fase1/rocket/prova). For each cycle it writes one line: a hash of all the outputs, read just before the
// edge, and a hash of the outputs read while the `ready` inputs are turned over in the middle of the cycle (no edge sees
// it): the outputs that depend on inputs of the same cycle must follow them.
// GRANDE: the large Rocket, which has the memory port. +CYCLES=FILE: the file of the lines.
`timescale 1ns/1ps

module axi_memory #(parameter A = 31, BYTES = 4096, SEED = 1) (
    input clock, input reset, input turn,
    output aw_ready, input aw_valid, input [3:0] aw_id, input [A-1:0] aw_addr, input [7:0] aw_len, input [2:0] aw_size,
    output w_ready, input w_valid, input [63:0] w_data, input [7:0] w_strb, input w_last,
    input b_ready, output reg b_valid, output reg [3:0] b_id, output [1:0] b_resp,
    output ar_ready, input ar_valid, input [3:0] ar_id, input [A-1:0] ar_addr, input [7:0] ar_len, input [2:0] ar_size,
    input r_ready, output reg r_valid, output reg [3:0] r_id, output reg [63:0] r_data, output [1:0] r_resp, output reg r_last);
  localparam I = $clog2(BYTES / 8);
  reg [63:0] mem [0:BYTES/8-1];
  reg awr, wr, arr, writing, reading;
  reg [A-1:0] wa, ra;
  reg [2:0] ws, rs;
  reg [7:0] left;
  integer s = SEED, k;
  initial begin for (k = 0; k < BYTES / 8; k = k + 1) mem[k] = 0; {awr, wr, arr, writing, reading, b_valid, r_valid, r_last} = 0;
    b_id = 0; r_id = 0; r_data = 0; end
  assign aw_ready = awr ^ turn, w_ready = wr ^ turn, ar_ready = arr ^ turn, b_resp = 0, r_resp = 0;
  always @(posedge clock) if (reset) {awr, wr, arr, writing, reading, b_valid, r_valid, r_last} <= 0;
  else begin
    // writes: address, then the data, then the answer
    awr <= !writing && !b_valid && !(awr && aw_valid) && ($random(s) & 3) != 0;
    if (awr && aw_valid) begin writing <= 1; wa <= aw_addr; ws <= aw_size; b_id <= aw_id; end
    wr <= writing && !(wr && w_valid && w_last) && ($random(s) & 3) != 0;
    if (wr && w_valid) begin
      for (k = 0; k < 8; k = k + 1) if (w_strb[k]) mem[wa[3 +: I]][8*k +: 8] <= w_data[8*k +: 8];
      wa <= wa + (1 << ws);
      if (w_last) begin writing <= 0; b_valid <= 1; end
    end
    if (b_valid && b_ready) b_valid <= 0;
    // reads
    arr <= !reading && !(arr && ar_valid) && ($random(s) & 3) != 0;
    if (arr && ar_valid) begin reading <= 1; ra <= ar_addr; rs <= ar_size; left <= ar_len; r_id <= ar_id; end
    if (r_valid && r_ready) begin r_valid <= 0; r_last <= 0; if (r_last) reading <= 0; end
    else if (reading && !r_valid && ($random(s) & 1) != 0) begin
      r_valid <= 1; r_data <= mem[ra[3 +: I]]; r_last <= left == 0; left <= left - 1; ra <= ra + (1 << rs);
    end
  end
endmodule

`define MEMORY_PORT(P, W) \
  wire P``_aw_ready, P``_aw_valid, P``_aw_bits_lock, P``_w_ready, P``_w_valid, P``_w_bits_last, P``_b_ready, P``_b_valid; \
  wire P``_ar_ready, P``_ar_valid, P``_ar_bits_lock, P``_r_ready, P``_r_valid, P``_r_bits_last; \
  wire [3:0] P``_aw_bits_id, P``_aw_bits_cache, P``_aw_bits_qos, P``_ar_bits_id, P``_ar_bits_cache, P``_ar_bits_qos, P``_b_bits_id, P``_r_bits_id; \
  wire [W-1:0] P``_aw_bits_addr, P``_ar_bits_addr; \
  wire [7:0] P``_aw_bits_len, P``_ar_bits_len, P``_w_bits_strb; \
  wire [2:0] P``_aw_bits_size, P``_aw_bits_prot, P``_ar_bits_size, P``_ar_bits_prot; \
  wire [1:0] P``_aw_bits_burst, P``_ar_bits_burst, P``_b_bits_resp, P``_r_bits_resp; \
  wire [63:0] P``_w_bits_data, P``_r_bits_data;
`define MEMORY(P, W, SIZE, S) \
  axi_memory #(.A(W), .BYTES(SIZE), .SEED(S)) P``_memory (.clock, .reset, .turn, \
    .aw_ready(P``_aw_ready), .aw_valid(P``_aw_valid), .aw_id(P``_aw_bits_id), .aw_addr(P``_aw_bits_addr), .aw_len(P``_aw_bits_len), \
    .aw_size(P``_aw_bits_size), .w_ready(P``_w_ready), .w_valid(P``_w_valid), .w_data(P``_w_bits_data), .w_strb(P``_w_bits_strb), \
    .w_last(P``_w_bits_last), .b_ready(P``_b_ready), .b_valid(P``_b_valid), .b_id(P``_b_bits_id), .b_resp(P``_b_bits_resp), \
    .ar_ready(P``_ar_ready), .ar_valid(P``_ar_valid), .ar_id(P``_ar_bits_id), .ar_addr(P``_ar_bits_addr), .ar_len(P``_ar_bits_len), \
    .ar_size(P``_ar_bits_size), .r_ready(P``_r_ready), .r_valid(P``_r_valid), .r_id(P``_r_bits_id), .r_data(P``_r_bits_data), \
    .r_resp(P``_r_bits_resp), .r_last(P``_r_bits_last));
`define MEMORY_OUTPUTS(P) \
  P``_aw_valid, P``_aw_bits_id, P``_aw_bits_addr, P``_aw_bits_len, P``_aw_bits_size, P``_aw_bits_burst, P``_aw_bits_lock, P``_aw_bits_cache, \
  P``_aw_bits_prot, P``_aw_bits_qos, P``_w_valid, P``_w_bits_data, P``_w_bits_strb, P``_w_bits_last, P``_b_ready, P``_ar_valid, P``_ar_bits_id, \
  P``_ar_bits_addr, P``_ar_bits_len, P``_ar_bits_size, P``_ar_bits_burst, P``_ar_bits_lock, P``_ar_bits_cache, P``_ar_bits_prot, \
  P``_ar_bits_qos, P``_r_ready

module tb;
  reg clock = 0, reset = 1, turn = 0;
  reg [1:0] interrupts = 0;
  `MEMORY_PORT(mmio, 31)
  `MEMORY(mmio, 31, 4096, 3)
`ifdef GRANDE
  `MEMORY_PORT(mem, 32)
  `MEMORY(mem, 32, 65536, 5)
`endif
  // the front port: the bench is the master, one transaction at a time, in the first KB of the memory at 0x80000000 (the
  // program has its stack at the other end) and, for the reads, in the boot ROM too
  wire front_aw_ready, front_w_ready, front_b_valid, front_ar_ready, front_r_valid, front_r_bits_last;
  wire [7:0] front_b_bits_id, front_r_bits_id;
  wire [1:0] front_b_bits_resp, front_r_bits_resp;
  wire [63:0] front_r_bits_data;
  reg front_aw_valid = 0, front_w_valid = 0, front_ar_valid = 0, b_ready = 0, r_ready = 0;
  reg [7:0] front_aw_bits_id = 0, front_ar_bits_id = 0, front_w_bits_strb = 0, front_ar_bits_len = 0;
  reg [31:0] front_aw_bits_addr = 0, front_ar_bits_addr = 0;
  reg [63:0] front_w_bits_data = 0;
  wire front_b_ready = b_ready ^ turn, front_r_ready = r_ready ^ turn;
  wire [7:0] front_aw_bits_len = 0;
  wire [2:0] front_aw_bits_size = 3, front_ar_bits_size = 3, front_aw_bits_prot = 1, front_ar_bits_prot = 1;
  wire [1:0] front_aw_bits_burst = 1, front_ar_bits_burst = 1;
  wire front_aw_bits_lock = 0, front_ar_bits_lock = 0, front_w_bits_last = 1;
  wire [3:0] front_aw_bits_cache = 0, front_ar_bits_cache = 0, front_aw_bits_qos = 0, front_ar_bits_qos = 0;

  FnxRocketPorte dut (.*);

  wire [`ifdef GRANDE 1023 `else 639 `endif : 0] outputs = {
`ifdef GRANDE
    `MEMORY_OUTPUTS(mem),
`endif
    `MEMORY_OUTPUTS(mmio), front_aw_ready, front_w_ready, front_b_valid, front_b_bits_id, front_b_bits_resp, front_ar_ready,
    front_r_valid, front_r_bits_id, front_r_bits_data, front_r_bits_resp, front_r_bits_last};

  function [63:0] hash(input [63:0] h, input [$bits(outputs)-1:0] x);
    hash = h;
    for (int i = 0; i < $bits(outputs) / 64; i++) hash = (hash ^ x[64*i +: 64]) * 64'h100000001b3 ^ hash >> 29;
  endfunction

  localparam [63:0] START = 64'hcbf29ce484222325;
  reg [63:0] edge_hash = START, turn_hash = START, one, two;
  integer f, cycle = 0, runs = 0, after = 0, s = 7, front_busy = 0, reads = 0, writes = 0, turned = 0;
  reg [1023:0] name;
  initial begin
    if (!$value$plusargs("CYCLES=%s", name)) name = "cycles.txt";
    f = $fopen(name, "w");
    forever begin
      #4 one = hash(START, outputs);            // just before the edge
      edge_hash = hash(edge_hash, outputs);
      #1 clock = 1;
      #3 two = hash(START, outputs); turn = 1;  // the ready inputs turned over: no edge here
      #1 if (hash(START, outputs) != two) turned = turned + 1;
      two = hash(START, outputs); turn_hash = hash(turn_hash, outputs); turn = 0;
      #1 clock = 0;
      $fdisplay(f, "%0d %h %h", cycle, one, two);
    end
  end

  always @(posedge clock) begin
    cycle <= cycle + 1;
    if (cycle == 20) reset <= 0;
    if (after == 1) reset <= 1;
    if (after == 21) begin reset <= 0; mmio_memory.mem[0] = 0; end
    if (after != 0) after <= after == 21 ? 0 : after + 1;
    if (!reset && after == 0 && mmio_memory.mem[0][31:0] == 32'hc0ffee01) begin
      runs <= runs + 1;
      $display("run %0d: cycle %0d, value %h, mcycle %0d, minstret %0d", runs + 1, cycle, mmio_memory.mem[0][63:32],
               mmio_memory.mem[2][31:0], mmio_memory.mem[2][63:32]);
      if (runs == 0) after <= 1;
      else begin
        $display("G4 cycles %0d edge %h turn %h, cycles where the ready inputs change an output %0d, front reads %0d writes %0d",
                 cycle, edge_hash, turn_hash, turned, reads, writes);
        $fclose(f);
        $finish;
      end
    end
    if (cycle > 200000) begin $display("G4: the program did not finish"); $finish; end
    if (($random(s) & 63) == 0) interrupts <= $random(s);
    if (reset) begin {front_aw_valid, front_w_valid, front_ar_valid, b_ready, r_ready} <= 0; front_busy <= 0; end
    else begin
      if (front_busy == 0 && ($random(s) & 31) == 0) begin
        front_busy <= 1;
        if ($random(s) & 1) begin
          front_aw_valid <= 1; front_w_valid <= 1; front_aw_bits_addr <= 32'h80000000 + 8 * ($random(s) & 127); front_aw_bits_id <= $random(s);
          front_w_bits_data <= {$random(s), $random(s)}; front_w_bits_strb <= $random(s);
        end else begin
          front_ar_valid <= 1; front_ar_bits_addr <= ($random(s) & 1 ? 32'h80000000 : 32'h10000) + 64 * ($random(s) & 15); front_ar_bits_id <= $random(s);
          front_ar_bits_len <= $random(s) & 3;
        end
      end
      if (front_aw_valid && front_aw_ready) front_aw_valid <= 0;
      if (front_w_valid && front_w_ready) front_w_valid <= 0;
      if (front_ar_valid && front_ar_ready) front_ar_valid <= 0;
      b_ready <= $random(s); r_ready <= $random(s);
      if (front_b_valid && b_ready) begin front_busy <= 0; writes <= writes + 1; end
      if (front_r_valid && r_ready && front_r_bits_last) begin front_busy <= 0; reads <= reads + 1; end
    end
  end
endmodule
