// assign o[g*4 +: 4] = 4'((((W - (Q[g] + Q[g])) + $signed((K << 2)))) + a[3:0]);
module g3_54(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hc; localparam W = 2; localparam [7:0] Q = 8'h27;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = -2;
  assign o[g*4 +: 4] = 4'((((W - (Q[g] + Q[g])) + $signed((K << 2)))) + a[3:0]);
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
