
module case_10102953(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  reg a2 = 0; always @(posedge a1) a2 = ~a2;
  reg [5:0] ram3 [0:7]; wire [2:0] ram3_a = e; wire [2:0] ram3_b = (e | d); wire [5:0] ram3_d = (d + e); wire [5:0] ram3_e = d; reg [5:0] rd4;
  integer ram3_ia; always @(posedge a1) begin if (e[4]) for (ram3_ia = 0; ram3_ia < 3; ram3_ia = ram3_ia + 1) if (d[ram3_ia]) ram3[ram3_a][ram3_ia * 2 +: 2] <= ram3_d[ram3_ia * 2 +: 2]; rd4 <= ram3[ram3_a]; end
  integer ram3_ib; always @(posedge clk) begin if (sel) for (ram3_ib = 0; ram3_ib < 3; ram3_ib = ram3_ib + 1) if (d[ram3_ib]) ram3[ram3_b][ram3_ib * 2 +: 2] <= ram3_e[ram3_ib * 2 +: 2]; end
  wire b5 = sel;
  reg [5:0] z6; always @(posedge a1) if (a1) z6 <= e; else z6 = (rd4 | 6'd5);
  reg [5:0] q7;
  always @(posedge clk) if (sel) q7 <= d; else q7 <= rd4;
  reg [5:0] q8;
  always_ff @(negedge a2 iff en) q8 <= (q8 - d);
  wire [5:0] w9 = d;
  reg [5:0] q10 = 6'h2a;
  always @(posedge clk) if (en) q10 <= (q8 & rd4); else q10 <= (w9 + 6'h2a);
  assign o = {rd4, q7, q8, w9, q10}; assign p = {en, sel, a1, a2, b5};
endmodule
