module Mu2(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
interface Mu6(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; q <= x ^ 6'd5; end
endinterface
module case_3001028(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [5:0] p);
  wire [5:0] u2_y; wire u2_k; Mu2 u2(.c(clk), .x(d), .y(u2_y), .k(u2_k));
  reg f4 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f4 <= 1; else f4 <= u2_k;
  Mu6 u6(.c(u2_k), .x(q5)); wire [5:0] u6_y = u6.q; wire u6_k = u6.n[1];
endmodule
