module Mu6(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; q <= x ^ 6'd0; end assign y = q; assign k = n[1];
endmodule
module case_3001092(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [2:0] p);
  reg [5:0] t2; always @(posedge clk) t2 = (t2 & e);
  wire [5:0] u6_y; wire u6_k; Mu6 u6(.c(clk2), .x(t2), .y(u6_y), .k(u6_k));
endmodule
