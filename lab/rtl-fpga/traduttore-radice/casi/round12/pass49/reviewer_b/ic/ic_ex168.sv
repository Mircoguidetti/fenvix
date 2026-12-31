//C clk=2
module ic_ex168(input clk, input [30:0] a0, input signed [63:0] a1, input signed [0:0] a2, input signed [89:0] a3, output [1:0] ow1, output [69:0] ow4);
  logic [15:0] w0; assign w0 = {16{((~^a1[28:9]) & ~a0[12])}};
  logic [1:0] w1; assign w1 = 2'(((((a3[19] | !a3[88]) | !a2[0]) ? a3[20] : w0[13]) & !w0[2]));
  logic signed [31:0] w2; always_ff @(posedge clk) w2 <= (~((a1[44:13] << 25) >>> 14));
  logic [0:0] w3; always_comb begin w3 = ((a3[34] & (~a3[12] ? !w2[7] : (~w0[3] ~^ a1[28]))) || (a1[48] != (~a0[10] | (w1[1] ? ~a1[6] : !a1[57])))); if ((((|a2[0:0]) ^ a1[35]) || a0[25])) w3 = {1{w0[15]}}; end
  logic [69:0] w4; always_ff @(posedge clk) w4 <= (~w1[0] ? ({70{w1[0]}} & 70'(w3)) : (70'($signed(w3) * 1) - {70{(((w3[0:0] == 1'h1) | w2[16]) != (&w0[15:10]))}}));
  logic [1:0] w5; always_comb begin w5 = 2'h1; if ((|19'(a0 >> 4))) w5 = {w2[17:17], w4[21:21]}; end
  assign ow1 = w1, ow4 = w4;
endmodule
