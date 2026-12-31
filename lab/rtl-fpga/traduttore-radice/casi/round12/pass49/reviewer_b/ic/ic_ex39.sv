//C clk=2
module ic_ex39(input clk, input [63:0] a0, input [6:0] a1, input [6:0] a2, input signed [63:0] a3, output [7:0] ow2, output [63:0] ow3, output [0:0] ow5);
  logic [4:0] w0; assign w0 = {5{1'b1}};
  logic [4:0] w1; assign w1 = {~3'd0, {2{w0[0]}}};
  logic [7:0] w2; always_comb begin w2 = (w0[1] ? {~3'd1, {(~3'd3 << a1[2:1]), ~2'd3}} : (8'((w1) * 3) + 8'($unsigned(a3) - 3))); if (!a1[3]) w2 = (!w1[4] ? ((-({1'(w0 >> 3), a2[6:0]})) >> 4) : (8'($unsigned(w1) * 3) >> 3)); end
  logic signed [63:0] w3; assign w3 = ((({53'(w1), 11'd1682} << w2[6:0]) & 64'd244693681) >>> a1[4:0]);
  logic [4:0] w4; always_comb begin w4 = a2[4:0]; if ((~w2[7] & (w1[4:1] != w1[3:0]))) w4 = (-({5{(!w3[61] ? !a3[12] : (^a0[60:32]))}})); end
  logic [0:0] w5; assign w5 = ~a0[38];
  logic [0:0] w6; assign w6 = (&w3[9:7]);
  logic [63:0] w7; assign w7 = ((~{64{!w6[0]}}) >>> 20);
  assign ow2 = w2, ow3 = w3, ow5 = w5;
endmodule
