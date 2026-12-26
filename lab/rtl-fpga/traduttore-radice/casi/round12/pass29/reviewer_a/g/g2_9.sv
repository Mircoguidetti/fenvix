// if ($clog2(({3'(g), 2'd1} * (K << 0))) > (Q[g] < g ? g : g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g2_9(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hc0; localparam W = 3; localparam [7:0] Q = 8'hf8;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam signed [4:0] K = (W >>> 2);
  if ($clog2(({3'(g), 2'd1} * (K << 0))) > (Q[g] < g ? g : g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
