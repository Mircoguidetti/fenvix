// assign o[g*4 +: 4] = 4'(($signed(((g * g) * 2'(4'd9)))) + a[3:0]);
module g3_78(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h97; localparam [3:0] W = 5; localparam [7:0] Q = 8'h56;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = (g & W);
  assign o[g*4 +: 4] = 4'(($signed(((g * g) * 2'(4'd9)))) + a[3:0]);
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
