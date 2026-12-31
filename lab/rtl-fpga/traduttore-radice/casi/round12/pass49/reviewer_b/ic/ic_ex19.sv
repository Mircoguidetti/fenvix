//C clk=2
module ic_ex19(input clk, input signed [7:0] a0, input [7:0] a1, input signed [6:0] a2, input [2:0] a3, output [4:0] ow1, output [4:0] ow2, output [4:0] ow3, output [31:0] ow7, output [0:0] ow8);
  logic [0:0] w0; assign w0 = ~a3[1];
  logic [4:0] w1; always_comb begin w1 = (({4'(a2 >> 0), (a0[4:4] >> 7'(w0))} ^ (a0[6:2] ^ (a1[7:3] | a1[6:2]))) ^ (((5'(w0) ^ ~5'd3) + (a2[5:1] - 5'(a1 >> 2))) + ({a0[7:6], 3'(a1 >> 2)} | (a1[4:0] << 2)))); if ((w0[0:0] != {1{1'b1}})) w1 = {(~3'(!w0[0])), 2'($signed(a0) >>> 1)}; end
  logic [4:0] w2; assign w2 = 5'(w0);
  logic signed [4:0] w3; always_comb begin w3 = w1[4:0]; if (~w1[1]) w3 = ((5'h16 | {5{~w2[0]}}) | ({{1'(a2 >> 4), a0[6:6]}, (w1[2:0] + {3{1'b1}})} | (-((~a2[6:2]))))); end
  logic [31:0] w4; assign w4 = 32'((a2) >>> 16);
  logic [63:0] w5; always_comb begin w5 = {({(w2[0:0] ^ a2[0:0]), 4'((w0) - 1)} + w1[4:0]), (((59'h516ea4b8172cb54 & 59'(a3)) << 7'(w2)) / 59'd64)}; if (!w0[0]) w5 = (~({(~36'(w4)), (28'(w1) & 28'h83cf7b4)} >> w4[18:12])); end
  logic signed [1:0] w6; always_ff @(posedge clk) w6 <= a2[3:2];
  logic [31:0] w7; assign w7 = 32'(a3);
  logic [0:0] w8; assign w8 = !w6[0];
  logic [99:0] w9; assign w9 = (100'(w2) | 100'(((~w5[21] | (!w6[1] || a1[7])) ^ !w7[30])));
  assign ow1 = w1, ow2 = w2, ow3 = w3, ow7 = w7, ow8 = w8;
endmodule
