
module case_832000211(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [5:0] p);
  reg hold2;
`line 7 "x.v" 0
 always @* if (!clk) hold2 = sel; wire gclk1 = clk & hold2;
  reg [5:0] ram3 [0:7]; wire [2:0] ram3_a = e; wire [2:0] ram3_b = (d ^ 6'd5); wire [5:0] ram3_d = (d ^ e); wire [5:0] ram3_e = (d ^ 6'd0); reg [5:0] rd4;
  integer ram3_ia;
`line 7 "x.v" 0
 always @(posedge clk) begin if (sel) for (ram3_ia = 0; ram3_ia < 3; ram3_ia = ram3_ia + 1) if (e[ram3_ia]) ram3[ram3_a][ram3_ia * 2 +: 2] <= ram3_d[ram3_ia * 2 +: 2]; rd4 <= ram3[ram3_a]; end
  integer ram3_ib;
`line 7 "x.v" 0
 always @(posedge clk) begin if (sel) for (ram3_ib = 0; ram3_ib < 3; ram3_ib = ram3_ib + 1) if (d[ram3_ib]) ram3[ram3_b][ram3_ib * 2 +: 2] <= ram3_e[ram3_ib * 2 +: 2]; end
  reg a5 = 0;
`line 7 "x.v" 0
 always @(posedge gclk1) a5 = ~a5;
  localparam q6_on = 0; reg [5:0] q6 = 6'd5;
`line 7 "x.v" 0
 always @(posedge clk iff (q6_on && (~a5))) q6 <= (en ? rd4 : rd4);
  wire gclk7 = clk & en;
  reg [2:0] a9_n = 0;
`line 7 "x.v" 0
 always @(posedge clk2 or negedge rst_n) if (!rst_n) a9_n = 0; else a9_n = a9_n + 1; wire a9 = a9_n[2];
  reg [5:0] q10 = 6'h2a;
`line 7 "x.v" 0
 always_ff @(posedge clk iff rd4[5]) if ((a5 ^ sel)) q10 <= (rd4[2] ? q10 : q6);
  reg [3:0] rip11 = 0; for (genvar i = 0; i < 4; i = i + 1) begin : rip11_g wire c; if (i == 0) assign c = clk; else assign c = ~rip11[i-1];
`line 7 "x.v" 0
 always @(posedge c or negedge rst_n) if (!rst_n) rip11[i] <= 0; else rip11[i] <= ~rip11[i]; end
  reg [5:0] q12;
`line 7 "x.v" 0
 always @(negedge clk) q12 <= (q12 + e);
`line 7 "x.v" 0
 assign o = {rd4, q6, q10, q12};
`line 7 "x.v" 0
 assign p = {en, sel, a5, a9, rip11[0], rip11[3]};
endmodule
