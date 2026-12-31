//C clk=2
module ic_ex54(input clk, input [63:0] a0, input signed [30:0] a1, input [127:0] a2, input [6:0] a3, output [7:0] ow0, output [69:0] ow1, output [39:0] ow3, output [31:0] ow4, output [63:0] ow5);
  logic [7:0] w0; assign w0 = ((((^a0[33:32]) ? (a1[25:18] | a0[16:9]) : 8'((a0) >>> 1)) - a1[27:20]) >> a3[5:4]);
  logic [69:0] w1; assign w1 = (~{({59{1'b1}} >> 11), 11'(a3)});
  logic [39:0] w2; always_comb begin w2 = (~w1[59:20]); if (!w0[0]) w2 = {((((3'(a3 >> 2) < 3'd0) ^ a3[2]) && a0[8]) ? 3'(a0[28]) : ((w0[3:1] + a1[2:0]) << 7'(a0 >> 41))), 37'($unsigned(a1) - 1)}; end
  logic signed [39:0] w3; assign w3 = ((~(40'(a3) & (a0[63:24] ^ 40'(a1)))) | 40'(a1));
  logic signed [31:0] w4; assign w4 = 32'($signed(w0) - 3);
  logic [63:0] w5; assign w5 = {(!a0[33] ? ({13'hbc, w1[44:8]} >>> 3) : (((a3[6:5] != 2'h0) ? 50'(w2) : 50'(w3)) ^ (~50'(w2)))), (14'(w0) >> a3[6:0])};
  logic [0:0] w6; always_comb begin w6 = (!w4[5] ~^ (w1[69:14] == {56{1'b1}})); if (a1[7]) w6 = ((1'(w2 >> 24) - ({1{(w0[7] ^ a0[57])}} - 1'(a2 >> 63))) ^ ((w1[33:33] ^ ((a0[26] ^ a2[99]) ? ~1'd0 : w0[1:1])) % 1'd1)); end
  assign ow0 = w0, ow1 = w1, ow3 = w3, ow4 = w4, ow5 = w5;
endmodule
