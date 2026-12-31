//C clk=2
module ic_ex133(input clk, input signed [63:0] a0, input signed [89:0] a1, input signed [127:0] a2, input [31:0] a3, output [15:0] ow5);
  logic [63:0] w0; assign w0 = ((64'd1 / 64'd11) - (a2[126:63] ^ 64'($signed(a2) * 1)));
  logic [0:0] w1; assign w1 = (a0[60:4] <= 57'h1b6af8dec15859a);
  logic [0:0] w2; always_comb begin w2 = (((w1[0] | a1[43]) ? ~a1[45] : w1[0]) & (&a0[28:22])); if (((!a0[2] ^ a3[26]) || w1[0])) w2 = {1{!w0[37]}}; end
  logic [7:0] w3; assign w3 = (a3[29:22] ^ 8'(w1));
  logic [99:0] w4; assign w4 = (100'($signed(a0) - 3) << a1[69:68]);
  logic signed [15:0] w5; always_ff @(posedge clk) w5 <= (a3[31:16] | (~16'd1));
  logic signed [63:0] w6; assign w6 = a1[77:14];
  assign ow5 = w5;
endmodule
