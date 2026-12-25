module \inc-8 (input [7:0] a, output [7:0] y); assign y = a + 8'd1; endmodule
module c(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] y; \inc-8 u_i(.a(d), .y(y));
  always @(posedge clk) q <= y;
endmodule
