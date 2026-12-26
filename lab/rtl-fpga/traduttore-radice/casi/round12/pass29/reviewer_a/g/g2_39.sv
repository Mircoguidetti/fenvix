// s #(.R((((P[g +: 2]) << 0) - (-4 + g)))) u(a, o[g*4 +: 4]);
module g2_39(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h80; localparam W = 11; localparam [7:0] Q = 8'hbd;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = (W == 2'd1 ? W : 2'd1);
  s #(.R((((P[g +: 2]) << 0) - (-4 + g)))) u(a, o[g*4 +: 4]);
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
