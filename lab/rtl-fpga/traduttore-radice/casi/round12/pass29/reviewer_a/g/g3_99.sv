// s #(.R($signed(2'((Q[g] - g))))) u(a, o[g*4 +: 4]);
module g3_99(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hfa; localparam int W = 11; localparam [7:0] Q = 8'h25;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam [3:0] K = 3'sd0;
  s #(.R($signed(2'((Q[g] - g))))) u(a, o[g*4 +: 4]);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
