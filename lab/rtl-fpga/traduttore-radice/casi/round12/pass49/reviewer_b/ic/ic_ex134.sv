//C clk=2
module ic_ex134(input clk, input [15:0] a0, input [63:0] a1, input [127:0] a2, input [32:0] a3, output [31:0] ow1, output [0:0] ow2, output [31:0] ow3, output [31:0] ow4, output [4:0] ow5, output [0:0] ow6);
  logic [99:0] w0; always_comb begin w0 = 100'(a3); if (a2[23]) w0 = (100'(a3) << 61); end
  logic [31:0] w1; always_ff @(posedge clk) w1 <= a2[74:43];
  logic [0:0] w2; always_ff @(posedge clk) w2 <= !a1[22];
  logic signed [31:0] w3; assign w3 = 32'(((|w1[24:17]) && w0[51]));
  logic [31:0] w4; assign w4 = (32'(w0 >> 23) >>> a0[9:3]);
  logic [4:0] w5; always_ff @(posedge clk) w5 <= (a3[10:6] >> w0[67:61]);
  logic [0:0] w6; always_comb begin w6 = !w0[74]; if (((((!w2[0] ~^ a2[122]) ? (w0[16:15] < 2'd0) : (~w3[17] ~^ ~a1[15])) ^ ((a3[1] != ~a0[12]) & a1[60])) & a0[4])) w6 = 1'(a0 >> 1); end
  logic [99:0] w7; assign w7 = (100'd1 / 100'd19);
  logic [0:0] w8; assign w8 = !w6[0];
  assign ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow6 = w6;
endmodule
