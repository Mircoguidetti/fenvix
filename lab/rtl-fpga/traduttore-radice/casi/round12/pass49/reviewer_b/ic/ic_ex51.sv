//C clk=2
module ic_ex51(input clk, input signed [0:0] a0, input [127:0] a1, input [32:0] a2, input signed [127:0] a3, output [1:0] ow1, output [63:0] ow2, output [15:0] ow3, output [1:0] ow4, output [0:0] ow6, output [4:0] ow7, output [4:0] ow8, output [31:0] ow9, output [31:0] ow11, output [0:0] ow12, output [69:0] ow13);
  logic signed [99:0] w0; always_ff @(posedge clk) w0 <= {(a0[0] ? ({28{((^a0[0:0]) && (~^a1[76:72]))}} + {a2[30:5], a2[31:30]}) : (~a2[32] ? (~28'(a0)) : a3[76:49])), 72'(a0)};
  logic [1:0] w1; assign w1 = a2[21:20];
  logic signed [63:0] w2; assign w2 = 64'(a0);
  logic [15:0] w3; assign w3 = ~16'd1;
  logic signed [1:0] w4; always_comb begin w4 = ((-((~(2'(a0) - 2'd1)))) >> 3); if (w1[1]) w4 = {(((((((w0[24] ? a1[14] : w0[37]) | a3[36]) ^ ~w2[52]) & ~a2[21]) ? w0[50:50] : w0[62:62]) | (1'd1 - w2[3:3])) >>> 1), (1'($signed(w1) + 3) ^ ((!a2[32] ? 1'(w2 >> 41) : w0[13:13]) << 7'(a0)))}; end
  logic signed [7:0] w5; assign w5 = w3[7:0];
  logic [0:0] w6; assign w6 = (((a0[0] || (w5[0] ^ a1[111])) & (43'(w0 >> 33) > ~43'd1)) ~^ a3[63]);
  logic [4:0] w7; always_comb begin w7 = {5{((~|w0[17:16]) ~^ (w0[66] | ((~a3[95] & ~w5[3]) == (!w3[8] ^ w0[24]))))}}; if (a1[114]) w7 = {{4{a1[116]}}, ((!a1[85] ? a2[18:18] : w4[1:1]) ^ ((1'd1 - w6[0:0]) ^ (a1[3:3] >>> 2)))}; end
  logic [4:0] w8; always_ff @(posedge clk) w8 <= (5'(a1[99]) >>> 5);
  logic [31:0] w9; always_comb begin w9 = (w2[49:18] / 32'd25); if (~a0[0]) w9 = (~(((w2[42:11] >>> w8[4:0]) & 32'd1) | ({32{!a3[116]}} & {32{~w0[99]}}))); end
  logic [63:0] w10; always_comb begin w10 = ({{61{((~a2[13] ~^ (~|w1[1:0])) == (3'(a1 >> 72) > ~3'd1))}}, (~(a0[0] ? a3[89:87] : 3'h6))} & ((({64{1'b1}} & {64{1'b1}}) >>> 23) + 64'(w6))); if (~w1[0]) w10 = ((64'(w1) / 64'd79) | ((a1[113] == a1[33]) ? 64'(a1 >> 60) : 64'((a2) * 3))); end
  logic [31:0] w11; assign w11 = (-({32{(w0[23:23] <= 1'd1)}}));
  logic [0:0] w12; assign w12 = !w6[0];
  logic signed [69:0] w13; always_comb begin w13 = (~70'(w9)); if (!a0[0]) w13 = 70'(w5); end
  assign ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow6 = w6, ow7 = w7, ow8 = w8, ow9 = w9, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
