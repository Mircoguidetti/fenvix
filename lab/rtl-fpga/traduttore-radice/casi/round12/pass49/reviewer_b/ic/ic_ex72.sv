//C clk=2
module ic_ex72(input clk, input signed [30:0] a0, input signed [64:0] a1, input [0:0] a2, input [64:0] a3, output [31:0] ow3);
  logic signed [99:0] w0; always_comb begin w0 = {100{!a1[10]}}; if ((~|a1[58:55])) w0 = ((-(((100'(a0) / 100'd6) | (~100'd0)))) | {~40'd3, 60'((a1) >>> 1)}); end
  logic signed [0:0] w1; always_ff @(posedge clk) w1 <= !a2[0];
  logic [0:0] w2; always_comb begin w2 = (((a1[41:38] == 4'(a1 >> 25)) | a3[6]) & a2[0]); if (a2[0]) w2 = 1'(a0 >> 12); end
  logic [31:0] w3; assign w3 = {32{(a1[23:19] != 5'h5)}};
  logic [31:0] w4; assign w4 = 32'd0;
  assign ow3 = w3;
endmodule
