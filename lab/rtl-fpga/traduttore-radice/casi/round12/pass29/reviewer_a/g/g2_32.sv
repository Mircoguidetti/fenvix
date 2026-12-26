// s #(.R((((g % 4'd5) - (g == 3'd4 ? K : 3'd4)) + ((W == K ? g : K) & (g - g))))) u(a, o[g*4 +: 4]);
module g2_32(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h81; localparam int W = 9; localparam [7:0] Q = 8'hc;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam K = (3'd7 - g);
  s #(.R((((g % 4'd5) - (g == 3'd4 ? K : 3'd4)) + ((W == K ? g : K) & (g - g))))) u(a, o[g*4 +: 4]);
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
