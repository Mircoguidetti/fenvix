// s #(.R($clog2(((-7 - g) | (K & g))))) u(a, o[g*4 +: 4]);
module g2_19(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h4b; localparam [3:0] W = 10; localparam [7:0] Q = 8'h53;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam [3:0] K = -2;
  s #(.R($clog2(((-7 - g) | (K & g))))) u(a, o[g*4 +: 4]);
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
