// G4: bench of the two Rockets of phase 1 with their buses on the ports (FnxRocketPorte.scala). The same bench runs with
// the chip and with the generated wrapper. It has the memories outside the chip (AXI4, with random waits), it reads and
// writes the chip from the front port, it changes the interrupts, and it gives a second reset after the first run of the
// test program (fase1/rocket/prova). For each cycle it writes one line: a hash of all the outputs, read just before the
// edge, and a hash of the outputs read while inputs are turned over in the middle of the cycle (no edge sees it): the
// outputs that depend on inputs of the same cycle must follow them. `turn` has one bit for each kind of input (TURN_*): in
// each cycle one kind after the other, then all of them; clock and reset are never turned.
// At the end it prints the bits of the outputs that never changed: the run says nothing about them but their value.
// GRANDE: the large Rocket, which has the memory port. +CYCLES=FILE: the file of the lines.
`timescale 1ns/1ps
`define TURN_READY 0
`define TURN_VALID 1
`define TURN_ID 2
`define TURN_DATA 3
`define TURN_ANSWER 4
`define TURN_REQUEST 5
`define TURN_INTERRUPT 6

module axi_memory #(parameter A = 31, BYTES = 4096, SEED = 1) (
    input clock, input reset, input [6:0] turn,
    output aw_ready, input aw_valid, input [3:0] aw_id, input [A-1:0] aw_addr, input [7:0] aw_len, input [2:0] aw_size,
    output w_ready, input w_valid, input [63:0] w_data, input [7:0] w_strb, input w_last,
    input b_ready, output b_valid, output [3:0] b_id, output [1:0] b_resp,
    output ar_ready, input ar_valid, input [3:0] ar_id, input [A-1:0] ar_addr, input [7:0] ar_len, input [2:0] ar_size,
    input r_ready, output r_valid, output [3:0] r_id, output [63:0] r_data, output [1:0] r_resp, output r_last);
  localparam I = $clog2(BYTES / 8);
  reg [63:0] mem [0:BYTES/8-1];
  reg awr, wr, arr, writing, reading;
  reg [A-1:0] wa, ra;
  reg [2:0] ws, rs;
  reg [7:0] left;
  reg b_valid_q, r_valid_q, r_last_q;
  reg [3:0] b_id_q, r_id_q;
  reg [63:0] r_data_q;
  integer s = SEED, k;
  initial begin for (k = 0; k < BYTES / 8; k = k + 1) mem[k] = 0; {awr, wr, arr, writing, reading, b_valid_q, r_valid_q, r_last_q} = 0;
    b_id_q = 0; r_id_q = 0; r_data_q = 0; end
  assign aw_ready = awr ^ turn[`TURN_READY], w_ready = wr ^ turn[`TURN_READY], ar_ready = arr ^ turn[`TURN_READY];
  assign b_valid = b_valid_q ^ turn[`TURN_VALID], r_valid = r_valid_q ^ turn[`TURN_VALID];
  assign b_id = b_id_q ^ {4{turn[`TURN_ID]}}, r_id = r_id_q ^ {4{turn[`TURN_ID]}}, r_data = r_data_q ^ {64{turn[`TURN_DATA]}};
  // answers with an error (SLVERR or DECERR) for some addresses: in the second KB of the peripherals and,
  // in the memory, where only the front port goes (the first KB for the writes, a page in the middle for the reads)
  reg [1:0] b_error = 0, r_error = 0;
  always @(posedge clock) begin
    if (awr && aw_valid) b_error <= (A == 31 ? aw_addr[10] : aw_addr[15:10] == 0) && aw_addr[5] ? {1'b1, aw_addr[4]} : 0;
    if (arr && ar_valid) r_error <= (A == 31 ? ar_addr[10] : ar_addr[15:14] == 1) && ar_addr[8] ? {1'b1, ar_addr[7]} : 0;
  end
  assign b_resp = b_error ^ {2{turn[`TURN_ANSWER]}}, r_resp = r_error ^ {2{turn[`TURN_ANSWER]}}, r_last = r_last_q ^ turn[`TURN_ANSWER];
  always @(posedge clock) if (reset) {awr, wr, arr, writing, reading, b_valid_q, r_valid_q, r_last_q} <= 0;
  else begin
    // writes: address, then the data, then the answer
    awr <= !writing && !b_valid_q && !(awr && aw_valid) && ($random(s) & 3) != 0;
    if (awr && aw_valid) begin writing <= 1; wa <= aw_addr; ws <= aw_size; b_id_q <= aw_id; end
    wr <= writing && !(wr && w_valid && w_last) && ($random(s) & 3) != 0;
    if (wr && w_valid) begin
      for (k = 0; k < 8; k = k + 1) if (w_strb[k]) mem[wa[3 +: I]][8*k +: 8] <= w_data[8*k +: 8];
      wa <= wa + (1 << ws);
      if (w_last) begin writing <= 0; b_valid_q <= 1; end
    end
    if (b_valid_q && b_ready) b_valid_q <= 0;
    // reads
    arr <= !reading && !(arr && ar_valid) && ($random(s) & 3) != 0;
    if (arr && ar_valid) begin reading <= 1; ra <= ar_addr; rs <= ar_size; left <= ar_len; r_id_q <= ar_id; end
    if (r_valid_q && r_ready) begin r_valid_q <= 0; r_last_q <= 0; if (r_last_q) reading <= 0; end
    else if (reading && !r_valid_q && ($random(s) & 1) != 0) begin
      r_valid_q <= 1; r_data_q <= mem[ra[3 +: I]]; r_last_q <= left == 0; left <= left - 1; ra <= ra + (1 << rs);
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

`define FRONT_OUTPUTS \
  front_aw_ready, front_w_ready, front_b_valid, front_b_bits_id, front_b_bits_resp, front_ar_ready, front_r_valid, \
  front_r_bits_id, front_r_bits_data, front_r_bits_resp, front_r_bits_last

module tb;
  reg clock = 0, reset = 1;
  reg [6:0] turn = 0;
  reg [1:0] irq = 0;
  wire [1:0] interrupts = irq ^ {2{turn[`TURN_INTERRUPT]}};
  `MEMORY_PORT(mmio, 31)
  `MEMORY(mmio, 31, 4096, 3)
`ifdef GRANDE
  `MEMORY_PORT(mem, 32)
  `MEMORY(mem, 32, 65536, 5)
`endif
  // the front port: the bench is the master, one transaction at a time, in the first KB of the memory at 0x80000000 (the
  // program has its stack at the other end), in the second KB of the peripherals at 0x60000000 (through the chip and out of
  // its mmio port; the program uses the first words) and, for the reads,
  // in the rest of the 64 KB of the large Rocket (its cache writes lines back), in the boot ROM, in the first KB of the
  // peripherals and in the pending bits of the interrupt controller. The attributes are at random, the bursts INCR,
  // FIXED or WRAP (WRAP only with 2 or 4 words, as AXI4 wants)
  wire front_aw_ready, front_w_ready, front_b_valid, front_ar_ready, front_r_valid, front_r_bits_last;
  wire [7:0] front_b_bits_id, front_r_bits_id;
  wire [1:0] front_b_bits_resp, front_r_bits_resp;
  wire [63:0] front_r_bits_data;
  reg aw_valid = 0, w_valid = 0, ar_valid = 0, b_ready = 0, r_ready = 0;
  reg [7:0] aw_id = 0, ar_id = 0, w_strb = 0, ar_len = 0;
  reg [31:0] aw_addr = 0, ar_addr = 0;
  reg [63:0] w_data = 0;
  wire front_b_ready = b_ready ^ turn[`TURN_READY], front_r_ready = r_ready ^ turn[`TURN_READY];
  wire front_aw_valid = aw_valid ^ turn[`TURN_VALID], front_w_valid = w_valid ^ turn[`TURN_VALID], front_ar_valid = ar_valid ^ turn[`TURN_VALID];
  wire [7:0] front_aw_bits_id = aw_id ^ {8{turn[`TURN_ID]}}, front_ar_bits_id = ar_id ^ {8{turn[`TURN_ID]}};
  wire [31:0] front_aw_bits_addr = aw_addr ^ {32{turn[`TURN_REQUEST]}}, front_ar_bits_addr = ar_addr ^ {32{turn[`TURN_REQUEST]}};
  wire [7:0] front_ar_bits_len = ar_len ^ {8{turn[`TURN_REQUEST]}}, front_w_bits_strb = w_strb ^ {8{turn[`TURN_REQUEST]}};
  wire [63:0] front_w_bits_data = w_data ^ {64{turn[`TURN_DATA]}};
  reg [7:0] aw_len = 0, w_left = 0;
  reg [2:0] aw_size = 3, ar_size = 3;
  reg [23:0] attributes = 0;
  wire [7:0] front_aw_bits_len = aw_len ^ {8{turn[`TURN_REQUEST]}};
  wire [2:0] front_aw_bits_size = aw_size ^ {3{turn[`TURN_REQUEST]}}, front_ar_bits_size = ar_size ^ {3{turn[`TURN_REQUEST]}};
  function [1:0] burst(input [7:0] len, input [1:0] x); burst = x == 3 && len[0] ? 2 : x != 0; endfunction
  wire [1:0] front_aw_bits_burst = burst(aw_len, attributes[1:0]) ^ {2{turn[`TURN_REQUEST]}};
  wire [1:0] front_ar_bits_burst = burst(ar_len, attributes[3:2]) ^ {2{turn[`TURN_REQUEST]}};
  wire front_w_bits_last = (w_left == 0) ^ turn[`TURN_REQUEST], front_aw_bits_lock, front_ar_bits_lock;
  wire [2:0] front_aw_bits_prot, front_ar_bits_prot;
  wire [3:0] front_aw_bits_cache, front_ar_bits_cache, front_aw_bits_qos, front_ar_bits_qos;
  assign {front_aw_bits_lock, front_ar_bits_lock, front_aw_bits_prot, front_ar_bits_prot, front_aw_bits_cache, front_ar_bits_cache,
          front_aw_bits_qos, front_ar_bits_qos} = attributes ^ {24{turn[`TURN_REQUEST]}};
  localparam LINES = `ifdef GRANDE 1023 `else 15 `endif;

  FnxRocketPorte dut (.*);

`ifdef GRANDE
  `define OUTPUTS `MEMORY_OUTPUTS(mem), `MEMORY_OUTPUTS(mmio), `FRONT_OUTPUTS
`else
  `define OUTPUTS `MEMORY_OUTPUTS(mmio), `FRONT_OUTPUTS
`endif
  localparam BITS = $bits({`OUTPUTS});
  wire [(BITS + 63) / 64 * 64 - 1 : 0] outputs = {`OUTPUTS};

  function [63:0] hash(input [63:0] h, input [$bits(outputs)-1:0] x);
    hash = h;
    for (int i = 0; i < $bits(outputs) / 64; i++) hash = (hash ^ x[64*i +: 64]) * 64'h100000001b3 ^ hash >> 29;
  endfunction

  localparam [63:0] START = 64'hcbf29ce484222325;
  reg [63:0] edge_hash = START, turn_hash = START, one, two;
  integer f, cycle = 0, runs = 0, after = 0, s = 7, front_busy = 0, reads = 0, writes = 0, part, long, turned = 0, constant = 0;
  reg [$bits(outputs)-1:0] seen0 = 0, seen1 = 0, still;
  reg changed;
  reg [31:0] place;
  reg [1023:0] name;
  initial begin
    if (!$value$plusargs("CYCLES=%s", name)) name = "cycles.txt";
    f = $fopen(name, "w");
    forever begin
      #4 one = hash(START, outputs);            // just before the edge
      edge_hash = hash(edge_hash, outputs);
      seen0 = seen0 | ~outputs; seen1 = seen1 | outputs;
      #1 clock = 1;
      #3 two = hash(START, outputs); still = outputs; changed = 0;
      for (int k = 0; k < 8; k++) begin         // inputs turned over: no edge here
        turn = k == 7 ? '1 : 7'(1 << k);
        #100ps two = hash(two, outputs);
        if (outputs != still) changed = 1;
      end
      turn_hash = hash(turn_hash, two); turned = turned + 32'(changed); turn = 0;
      #1.2 clock = 0;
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
        $display("G4 cycles %0d edge %h turn %h, cycles where the inputs turned over change an output %0d, front reads %0d writes %0d",
                 cycle, edge_hash, turn_hash, turned, reads, writes);
        for (int i = 0; i < BITS; i++) if (!(seen0[i] && seen1[i])) constant = constant + 1;
        $display("bits of the outputs that never change %0d of %0d: %h", constant, BITS, ~(seen0[BITS-1:0] & seen1[BITS-1:0]));
        $fclose(f);
        $finish;
      end
    end
    if (cycle > 40000) begin $display("G4: the program did not finish"); $finish; end
    if (($random(s) & 63) == 0) irq <= $random(s);
    if (reset) begin {aw_valid, w_valid, ar_valid, b_ready, r_ready} <= 0; front_busy <= 0; end
    else begin
      if (front_busy == 0 && ($random(s) & 31) == 0) begin
        front_busy <= 1;
        attributes <= $random(s);
        if ($random(s) & 1) begin
          // one word or part of it, or 2 to 4 words
          part = $random(s) & 3; long = part == 3 ? $random(s) & 3 : 0;
          place = ($random(s) & 1 ? 32'h80000000 : 32'h60000400) + (long != 0 ? 32 * ($random(s) & 31) : (1 << part) * ($random(s) & ((1024 >> part) - 1)));
          aw_valid <= 1; w_valid <= 1; aw_id <= $random(s); aw_addr <= place; aw_size <= 3'(part); aw_len <= 8'(long); w_left <= 8'(long);
          w_data <= {$random(s), $random(s)}; w_strb <= 8'($random(s)) & 8'(((1 << (1 << part)) - 1) << place[2:0]);
        end else begin
          ar_valid <= 1; ar_id <= $random(s); ar_len <= $random(s) & 3; ar_size <= $random(s) & 3;
          case ($random(s) & 7)
            0, 1: ar_addr <= 32'h80000000 + 64 * ($random(s) & LINES);
            2: ar_addr <= 32'h10000 + 64 * ($random(s) & 15);
            3: begin ar_addr <= 32'h0c001000; ar_len <= 0; ar_size <= 2; end
            default: ar_addr <= 32'h60000000 + 32 * ($random(s) & 63);
          endcase
        end
      end
      if (aw_valid && front_aw_ready) aw_valid <= 0;
      if (w_valid && front_w_ready) begin
        if (w_left == 0) w_valid <= 0; else begin w_left <= w_left - 1; w_data <= {$random(s), $random(s)}; end
      end
      if (ar_valid && front_ar_ready) ar_valid <= 0;
      b_ready <= $random(s); r_ready <= $random(s);
      if (front_b_valid && b_ready) begin front_busy <= 0; writes <= writes + 1; end
      if (front_r_valid && r_ready && front_r_bits_last) begin front_busy <= 0; reads <= reads + 1; end
    end
  end
endmodule
