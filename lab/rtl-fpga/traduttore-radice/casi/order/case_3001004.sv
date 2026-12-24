module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_3001004(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [5:0] p, output logic [5:0] o_v7 [0:3]);
  reg [5:0] t2; always @(posedge clk) t2 = (t2 ^ 6'd5);
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk), .x(t2), .y(u4_y), .k(u4_k));
endmodule
