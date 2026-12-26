// s #(.R((((-3 * g) >= g ? (W - g) : g) + ((K - g) % 4'd5)))) u(a, o[g*4 +: 4]);
module g4_16(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h2e; localparam W = 10; localparam [7:0] Q = 8'h5c;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam signed [4:0] K = g;
  s #(.R((((-3 * g) >= g ? (W - g) : g) + ((K - g) % 4'd5)))) u(a, o[g*4 +: 4]);
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
