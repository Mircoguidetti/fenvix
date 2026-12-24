module Mu6(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd0; end assign y = q; assign k = n[1];
endmodule
module case_10302933(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  reg f1 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) f1 <= 1; else f1 <= en;
  wire r2 = rst_n | en;
  reg [5:0] \q3-a ; always @(posedge clk) \q3-a  <= (e - d);
  reg [5:0] ram4 [0:3]; wire [2:0] ram4_a = ((e[1] & sel) ? d : d); wire [2:0] ram4_b = \q3-a ; wire [5:0] ram4_d = (d | d); wire [5:0] ram4_e = (e + 6'd0); reg [5:0] rd5;
  integer ram4_ia; always @(posedge clk) begin if (sel) for (ram4_ia = 0; ram4_ia < 3; ram4_ia = ram4_ia + 1) if (e[ram4_ia]) ram4[ram4_a][ram4_ia * 2 +: 2] <= ram4_d[ram4_ia * 2 +: 2]; rd5 <= ram4[ram4_a]; end
  integer ram4_ib; always @(posedge clk2) begin if (d[1]) for (ram4_ib = 0; ram4_ib < 3; ram4_ib = ram4_ib + 1) if (d[ram4_ib]) ram4[ram4_b][ram4_ib * 2 +: 2] <= ram4_e[ram4_ib * 2 +: 2]; end
  always @(posedge clk2) if (\q3-a [0]) $display("%d", d);
  wire [5:0] u6_y; wire u6_k; Mu6 u6(.c(clk2), .x(e), .y(u6_y), .k(u6_k));
  reg [5:0] q7;
  always @(posedge clk3 or negedge rst_n) if (!rst_n) q7 <= u6_y; else q7 <= (d & rd5);
  reg [5:0] q8 = 0; always @(posedge clk3 or negedge rst_n) if (!rst_n) q8 <= 6'd0; else if ($rose(\q3-a [3])) q8 <= q8 + 1;
  reg [5:0] q9;
  always @(posedge clk2 or negedge r2) if (!r2) q9 <= 6'd5; else q9 <= \q3-a ;
  assign o = {\q3-a , rd5, u6_y, q7, q8, q9}; assign p = {en, sel, f1, u6_k};
endmodule
