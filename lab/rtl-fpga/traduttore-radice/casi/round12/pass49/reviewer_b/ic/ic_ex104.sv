//C clk=2
module ic_ex104(input clk, input [7:0] a0, input [6:0] a1, input [63:0] a2, input [7:0] a3, output [63:0] ow0, output [32:0] ow1, output [0:0] ow2, output [7:0] ow3, output [4:0] ow5);
  logic [63:0] w0; assign w0 = (-({(~{1'(a2 >> 18), a3[0:0]}), (62'(a0) & (a2[61:0] >> a0[7:3]))}));
  logic signed [32:0] w1; assign w1 = 33'(!a3[6]);
  logic [0:0] w2; always_ff @(posedge clk) w2 <= w0[30];
  logic [7:0] w3; assign w3 = w1[7:0];
  logic [4:0] w4; always_comb begin w4 = w0[39:35]; if ((^a3[6:1])) w4 = ((a3[4:4] != 1'd1) ? (-(((w0[37:33] / 5'd22) & {5{(~^w0[63:28])}}))) : ((5'($unsigned(w2) >>> 2) >>> 3) + (a0[5:1] | 5'($unsigned(a1) + 1)))); end
  logic [4:0] w5; always_ff @(posedge clk) w5 <= w1[9:5];
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3, ow5 = w5;
endmodule
