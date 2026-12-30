// memories: byte enables, true dual port (2 clocks), write-first, output register, power gating flags, init by loop, scrubber; line-wide
module sram_1r1w #(parameter int D = 64, W = 128, BE = 8, parameter string MODE = "RF", parameter int LAT = 1) (input clk, input we, input [$clog2(D)-1:0] wa, input [W/BE-1:0] wbe, input [W-1:0] wd, input re, input [$clog2(D)-1:0] ra, output [W-1:0] rd);
  reg [W-1:0] mem [0:D-1]; reg [W-1:0] q0; integer i;
  always @(posedge clk) if (we) for (i = 0; i < W/BE; i = i + 1) if (wbe[i]) mem[wa][i*BE +: BE] <= wd[i*BE +: BE];
  generate if (MODE == "WF") begin : wf
      reg [W-1:0] bp; reg [W/BE-1:0] m; always @(posedge clk) if (re) begin q0 <= mem[ra]; bp <= wd; m <= (we && wa == ra) ? wbe : {W/BE{1'b0}}; end
      wire [W-1:0] mm; genvar g; for (g = 0; g < W/BE; g = g + 1) assign mm[g*BE +: BE] = m[g] ? bp[g*BE +: BE] : q0[g*BE +: BE];
      if (LAT == 2) begin reg [W-1:0] q1; always @(posedge clk) q1 <= mm; assign rd = q1; end else assign rd = mm;
    end else begin : rf always @(posedge clk) if (re) q0 <= mem[ra]; assign rd = q0; end endgenerate
endmodule
module tdp #(parameter D = 32, W = 36) (input ca, cb, ea, eb, wa, wb, input [$clog2(D)-1:0] aa, ab, input [W-1:0] da, db, output reg [W-1:0] qa, qb);
  reg [W-1:0] ram [D-1:0];
  always @(posedge ca) if (ea) begin if (wa) ram[aa] <= da; else qa <= ram[aa]; end
  always @(posedge cb) if (eb) begin if (wb) ram[ab] <= db; else qb <= ram[ab]; end
endmodule
module e2 (input clk, clk2, rst, input we, re, input [5:0] wa, ra, input [15:0] wbe, input [127:0] wd, output [127:0] r1, r2, input ea, eb, wA, wB, input [4:0] aa, ab, input [35:0] da, db, output [35:0] qa, qb, output reg [15:0] par, output reg bad, output reg [5:0] sp);
  sram_1r1w #(.MODE("RF")) u0 (clk, we, wa, wbe, wd, re | scrub, scrub ? sp : ra, r1); wire scrub = ~re & ~we;
  sram_1r1w #(.D(48), .MODE("WF"), .LAT(2)) u1 (.clk(clk), .we(we && wa < 48), .wa, .wbe, .wd, .re(re && ra < 48), .ra, .rd(r2));
  tdp u2 (clk, clk2, ea, eb, wA, wB, aa, ab, da, db, qa, qb);
  reg sq; reg [15:0] exp_ [0:63]; reg [5:0] spq; wire [15:0] pc; genvar g; generate for (g = 0; g < 16; g = g + 1) begin : p assign pc[g] = ^r1[g*8 +: 8]; end endgenerate
  integer k; initial for (k = 0; k < 64; k = k + 1) exp_[k] = 16'h0;
  always @(posedge clk) begin if (we) for (int b = 0; b < 16; b++) if (wbe[b]) exp_[wa][b] <= ^wd[b*8 +: 8];
    if (rst) begin sp <= 0; sq <= 0; bad <= 0; end else begin sq <= scrub; spq <= sp; if (scrub) sp <= sp + 1; if (sq) begin par <= pc; if (pc != exp_[spq]) bad <= 1; end end end
endmodule
