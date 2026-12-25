module pp #(parameter signed P = 1)(input [3:0] x, output [23:0] y); assign y = x + P; endmodule
module sub(input [4:0] x, output signed [6:0] y); assign y = x; endmodule
module case_1050000028(input clk, input [3:0] a, input [6:0] b, input signed [3:0] s, input signed [6:0] t, input [1:0] c, input [11:0] e, output reg [23:0] o);
  integer i; reg signed [1:0] q; reg signed [6:0] z;
  wire [15:0] w; genvar g; generate for (g = 0; g < 16; g = g + 1) begin : gg assign w[g] = (a << c) > g - 3; end endgenerate
  always @(posedge clk) begin q = 0; z = 0; o = w; end
endmodule

