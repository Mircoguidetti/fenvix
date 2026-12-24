module Mu1(input c, input [5:0] x, output [5:0] y, output k);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; q <= x ^ 6'd0; end assign y = q; assign k = n[1];
endmodule
module case_3000151(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [8:0] p);
  wire [5:0] u1_y; wire u1_k; Mu1 u1(.c(clk), .x(e), .y(u1_y), .k(u1_k));
  reg a2 = 0; always @(posedge clk) a2 = ~a2;
  assign h7 = d[1] | h6;
  assign h6 = (u1_k ^ ((~u1_k) | a2)) & h7;
  reg [5:0] q9;
  always_ff @(posedge clk iff (h6 ^ u1_k)) q9 <= (u1_y & 6'd0);
endmodule
