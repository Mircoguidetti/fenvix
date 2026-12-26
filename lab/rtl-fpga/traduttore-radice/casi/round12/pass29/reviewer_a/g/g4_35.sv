// localparam [5:0] R = (((W ^ g) - (g * g)) | {3'((K / 4'd5)), 2'd1}); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g4_35(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h65; localparam W = 5; localparam [7:0] Q = 8'hc2;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = (W + W);
  localparam [5:0] R = (((W ^ g) - (g * g)) | {3'((K / 4'd5)), 2'd1}); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
