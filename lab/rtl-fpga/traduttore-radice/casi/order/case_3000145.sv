module Mu12(input c, input [5:0] x, output [5:0] y, output k);
endmodule
module case_3000145(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [10:0] p);
  reg a1 = 0; reg [5:0] q2; always @(posedge clk2) begin a1 = sel; q2 <= (e - e); end
  reg [5:0] l8; always @* if (!a1) l8 = 6'd0; else if (clk2 & q2[4]) l8 = (e & q2);
  reg f11; always @(posedge clk2 or negedge a1) if (!a1) f11 <= 0; else f11 <= q2[2];
  wire [5:0] u12_y; wire u12_k; Mu12 u12(.c(clk), .x(e), .y(u12_y), .k(u12_k));
  assign o = {l8}; assign p = {u12_k};
endmodule
