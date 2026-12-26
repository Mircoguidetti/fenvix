// if ((8'd227 + (6'(g) | (g % 4'd5))) != K) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g4_59(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h41; localparam int W = 1; localparam [7:0] Q = 8'h40;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam [3:0] K = 6'(g);
  if ((8'd227 + (6'(g) | (g % 4'd5))) != K) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
