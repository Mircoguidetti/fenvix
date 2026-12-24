module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
interface Mu5(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end
endinterface
module Mu6(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_10100766(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p);
  reg a1 = 0; always @(posedge clk2) a1 = ~a1;
  reg [5:0] ram2 [0:3]; wire [2:0] ram2_a = e; wire [2:0] ram2_b = (d & e); wire [5:0] ram2_d = ((a1 & (~sel)) ? d : d); wire [5:0] ram2_e = (d + 6'd5); reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk2) begin if (sel) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (d[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge a1) begin if (en) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (e[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk2), .x(rd3), .y(u4_y), .k(u4_k));
  Mu5 u5(.c(clk2), .x(u4_y)); wire [5:0] u5_y = u5.q; wire u5_k = u5.n[1];
  wire [5:0] u6_y; wire u6_k; Mu6 u6(.c(clk2), .x(d), .y(u6_y), .k(u6_k));
  wire s7 = a1 & u6_k;
  reg [5:0] q8;
  always @(posedge clk) if (rd3[5]) q8 <= (rd3 + u4_y); else q8 <= (d | e);
  assign o = {rd3, u4_y, u5_y, u6_y, q8}; assign p = {en, sel, a1, u4_k, u5_k, u6_k, s7};
endmodule
