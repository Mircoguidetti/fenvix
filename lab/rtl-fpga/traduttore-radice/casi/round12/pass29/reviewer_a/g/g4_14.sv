// assign o[g*4 +: 4] = 4'(((((W < g ? g : g) | (g * 5'd24)) | $clog2((W - g)))) + a[3:0]);
module g4_14(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'haf; localparam int W = 9; localparam [7:0] Q = 8'h80;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = (g | W);
  assign o[g*4 +: 4] = 4'(((((W < g ? g : g) | (g * 5'd24)) | $clog2((W - g)))) + a[3:0]);
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
