//C clk=2
module ic_ex84(input clk, input [32:0] a0, input signed [62:0] a1, input [89:0] a2, input [7:0] a3, output [4:0] ow0, output [15:0] ow1, output [99:0] ow2, output [0:0] ow6);
  logic [4:0] w0; assign w0 = a1[28:24];
  logic [15:0] w1; assign w1 = ((-(((!a2[41] ? 16'(w0) : 16'(a2 >> 61)) | (16'(a3) << 2)))) - ((2'(w0 >> 0) > 2'd0) ? (16'd7664 & (~a1[21:6])) : (~a0[25] ? a1[38:23] : (-(a1[52:37])))));
  logic [99:0] w2; assign w2 = ({100{((a0[18:8] != 11'd0) ? (a0[4] ^ (&a3[3:1])) : (a3[7:5] != w0[4:2]))}} >>> 48);
  logic [69:0] w3; always_ff @(posedge clk) w3 <= 70'd576677419;
  logic [99:0] w4; assign w4 = 100'(w1);
  logic [4:0] w5; always_comb begin w5 = ((w3[14] ? ((w0[4:0] << w0[4:0]) - w0[4:0]) : (~5'($unsigned(a3) + 3))) ^ ({(4'h6 & 4'(w4 >> 38)), ({1{1'b1}} | 1'(w2 >> 64))} >>> 4)); if ((((w4[43:43] == w1[11:11]) | w2[16]) ~^ (~a3[6] != ~w0[2]))) w5 = a1[41:37]; end
  logic [0:0] w6; always_comb begin w6 = a3[1]; if (!w4[38]) w6 = 1'h0; end
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow6 = w6;
endmodule
