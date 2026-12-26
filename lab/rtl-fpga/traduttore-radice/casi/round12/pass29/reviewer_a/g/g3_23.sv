// localparam int R = (P[W +: 2]); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g3_23(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hd4; localparam [3:0] W = 9; localparam [7:0] Q = 8'h46;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = (W - g);
  localparam int R = (P[W +: 2]); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
