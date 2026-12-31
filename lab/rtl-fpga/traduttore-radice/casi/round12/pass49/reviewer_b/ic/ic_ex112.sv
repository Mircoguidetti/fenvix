//C clk=2
module ic_ex112(input clk, input [2:0] a0, input [127:0] a1, input signed [63:0] a2, input [6:0] a3, output [39:0] ow2, output [7:0] ow5, output [63:0] ow6, output [7:0] ow8);
  logic signed [0:0] w0; assign w0 = ((a1[16] ^ !a2[53]) ? (a3[0] ? a1[3] : ~a0[2]) : (!a2[23] != (a3[6] ^ a1[84])));
  logic signed [63:0] w1; always_ff @(posedge clk) w1 <= ((-(((~64'(a1 >> 8)) >> a3[5:1]))) | ~64'd0);
  logic signed [39:0] w2; assign w2 = 40'(a3);
  logic [0:0] w3; always_comb begin w3 = !w0[0]; if ((&a0[2:1])) w3 = w2[1:1]; end
  logic signed [39:0] w4; always_comb begin w4 = a1[45:6]; if ((^1'(a0 >> 1))) w4 = (~(~({a2[50:39], w1[63:36]} >>> a2[28:22]))); end
  logic [7:0] w5; always_comb begin w5 = 8'($unsigned(a3) >>> 4); if ((^w3[0:0])) w5 = 8'(a3); end
  logic [63:0] w6; always_comb begin w6 = 64'(a0); if ((w0[0] && (a2[62] & w0[0]))) w6 = {64{(((w5[6:6] == ~1'd0) && ~w0[0]) ~^ (^a3[6:0]))}}; end
  logic [7:0] w7; assign w7 = a1[20:13];
  logic [7:0] w8; always_ff @(posedge clk) w8 <= ((w4[38:31] >>> 6) & ~8'd1);
  logic signed [7:0] w9; always_comb begin w9 = (w1[11:4] % 8'd38); if (((|27'(w4 >> 5)) ? (!w6[15] & !w0[0]) : !w4[32])) w9 = (a3[6] ? 8'd0 : {8{(w6[34:32] >= 3'd1)}}); end
  logic [0:0] w10; always_ff @(posedge clk) w10 <= ((~&w3[0:0]) == (w8[3] ~^ a0[1]));
  assign ow2 = w2, ow5 = w5, ow6 = w6, ow8 = w8;
endmodule
