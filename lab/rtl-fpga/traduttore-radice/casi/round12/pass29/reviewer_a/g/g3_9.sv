// localparam [5:0] R = $signed(((g % 3) >> 1)); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g3_9(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h30; localparam [3:0] W = 3; localparam [7:0] Q = 8'hdf;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = 2'(W);
  localparam [5:0] R = $signed(((g % 3) >> 1)); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
