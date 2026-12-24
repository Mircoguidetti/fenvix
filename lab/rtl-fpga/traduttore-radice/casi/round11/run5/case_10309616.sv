interface Mu6(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module case_10309616(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [2:0] p);
  reg [5:0] ram1 [0:7]; wire [2:0] ram1_a = ((~en) ? e : d); wire [2:0] ram1_b = (d[4] ? d : e); wire [5:0] ram1_d = (e[2] ? e : e); wire [5:0] ram1_e = (d | 6'd0); reg [5:0] rd2;
  integer ram1_ia; always @(posedge clk) begin if (sel) for (ram1_ia = 0; ram1_ia < 3; ram1_ia = ram1_ia + 1) if (e[ram1_ia]) ram1[ram1_a][ram1_ia * 2 +: 2] <= ram1_d[ram1_ia * 2 +: 2]; rd2 <= ram1[ram1_a]; end
  integer ram1_ib; always @(posedge clk3) begin if (en) for (ram1_ib = 0; ram1_ib < 3; ram1_ib = ram1_ib + 1) if (d[ram1_ib]) ram1[ram1_b][ram1_ib * 2 +: 2] <= ram1_e[ram1_ib * 2 +: 2]; end
  reg [5:0] q3;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q3 <= 6'd0; else if ((sel | en)) q3 <= (rd2 & 6'h2a); else q3 <= (e - d);
  reg [5:0] q4 = 6'd63;
  always @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 6'd5; else if (((~en) ^ rd2[3])) q4 <= q4;
  reg [5:0] l5; always_latch if (sel) l5 = e;
  Mu6 u6(.c(clk3), .x(q4)); wire [5:0] u6_y = u6.q; wire u6_k = u6.n[1];
  reg [5:0] l7; always @* if (!rst_n) l7 = 6'd5; else if (!clk) l7 = (u6_y ^ 6'd0);
  reg [5:0] q8;
  always @(posedge clk) if (!rst_n) q8 <= 6'h2a; else q8 <= (en ? d : e);
  assign o = {rd2, q3, q4, l5, u6_y, l7, q8}; assign p = {en, sel, u6_k};
endmodule
