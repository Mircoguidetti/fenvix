//C clk=2
module ic_ex102(input clk, input [31:0] a0, input signed [0:0] a1, input [63:0] a2, input signed [0:0] a3, output [32:0] ow0, output [0:0] ow4);
  logic [32:0] w0; assign w0 = (-(((-({a2[28:25], 29'(a3)})) >>> 16)));
  logic signed [4:0] w1; always_comb begin w1 = a2[59:55]; if ((((|w0[10:9]) ~^ ((~&a0[8:7]) | w0[8])) && ((a0[31:12] < 20'(a3)) == ((!a3[0] | w0[9]) ^ (a0[18] == w0[18]))))) w1 = (5'(a3) ^ a0[12:8]); end
  logic [0:0] w2; always_ff @(posedge clk) w2 <= (a3[0] & !w1[4]);
  logic signed [31:0] w3; always_ff @(posedge clk) w3 <= ((32'($unsigned(w2) + 1) / 32'd60) & (({32{((~&w2[0:0]) ^ ((a2[41] && w2[0]) ~^ (~w2[0] ^ (w1[1] ~^ a2[4]))))}} >> 25) & {32{(((~|w1[3:1]) & ((a0[29:29] != 1'd1) | (~&a0[11:8]))) | (^w2[0:0]))}}));
  logic [0:0] w4; assign w4 = ((!a2[18] | (!a2[56] == !a0[23])) | a1[0]);
  assign ow0 = w0, ow4 = w4;
endmodule
