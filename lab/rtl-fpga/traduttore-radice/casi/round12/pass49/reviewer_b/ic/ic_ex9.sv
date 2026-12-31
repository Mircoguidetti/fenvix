//C clk=2
module ic_ex9(input clk, input signed [64:0] a0, input signed [15:0] a1, input [6:0] a2, input [15:0] a3, output [69:0] ow0, output [1:0] ow2, output [39:0] ow3, output [99:0] ow4, output [15:0] ow5, output [39:0] ow6, output [1:0] ow8, output [32:0] ow10, output [63:0] ow11, output [63:0] ow12);
  logic [69:0] w0; assign w0 = (((((!a0[47] ~^ !a3[14]) ? 70'(a2) : 70'(a2)) >>> a2[3:2]) | (70'(a2) ^ ((~a0[41] & ~a2[2]) ? 70'(a2) : 70'(a0)))) & ((70'(a2) & 70'(a3)) >> a3[8:4]));
  logic [15:0] w1; assign w1 = (~16'd0 ^ {12'(a1 >> 0), (~((|46'(w0 >> 7)) ? w0[26:23] : 4'(a3 >> 8)))});
  logic signed [1:0] w2; always_comb begin w2 = ((a1[15:1] != 15'(a2)) ? (((&3'(a0 >> 25)) ? w1[7:6] : ((((&a3[5:0]) ^ (a0[27] ? !w0[33] : (~&12'(a1 >> 0)))) ^ (a3[14:14] == ~1'd0)) ? 2'(a2 >> 0) : a2[2:1])) ^ (a3[15] ? (~2'd1 ^ {2{1'b1}}) : (a0[9:8] ^ a1[14:13]))) : ((-((w0[44:43] >>> a2[4:0]))) ^ a0[39:38])); if (!a3[14]) w2 = {a3[1:1], 1'(w0 >> 22)}; end
  logic signed [39:0] w3; always_ff @(posedge clk) w3 <= 40'($signed(a0) * 20);
  logic [99:0] w4; assign w4 = 100'(a1);
  logic [15:0] w5; always_ff @(posedge clk) w5 <= w4[80:65];
  logic [39:0] w6; always_comb begin w6 = 40'($unsigned(w0) - 1); if (!w0[10]) w6 = (({18'(w2), (22'(w1) >>> 11)} >>> 40) | 40'(w2)); end
  logic [0:0] w7; assign w7 = (w0[55] == ((|a3[8:8]) && w0[62]));
  logic signed [1:0] w8; assign w8 = (~((w0[34:33] << 3) & 2'(w7)));
  logic [4:0] w9; assign w9 = (~{(w1[10] ? w5[9:7] : {w2[1:0], w8[0:0]}), {(a3[4:4] ^ w1[9:9]), (-(w8[0:0]))}});
  logic [32:0] w10; always_ff @(posedge clk) w10 <= {33{(|w3[6:5])}};
  logic signed [63:0] w11; always_ff @(posedge clk) w11 <= (w0[69:6] >>> w6[35:29]);
  logic [63:0] w12; assign w12 = {64{a2[2]}};
  assign ow0 = w0, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow6 = w6, ow8 = w8, ow10 = w10, ow11 = w11, ow12 = w12;
endmodule
