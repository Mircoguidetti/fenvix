//C clk=2
module ic_ex152(input clk, input [6:0] a0, input [64:0] a1, input [0:0] a2, input [63:0] a3, output [0:0] ow1, output [63:0] ow2, output [0:0] ow4, output [15:0] ow5, output [99:0] ow6, output [32:0] ow8, output [15:0] ow9, output [0:0] ow10);
  logic [39:0] w0; always_ff @(posedge clk) w0 <= ((~(40'd830514778 - 40'(a2))) >> a0[5:4]);
  logic signed [0:0] w1; assign w1 = ~a0[3];
  logic [63:0] w2; assign w2 = {(~w1[0] ? (37'd25057504 / 37'd45) : (-({~21'd3, 16'(a2)}))), {((2'(a2) & a0[3:2]) >> 1), (a1[46:22] >> 9)}};
  logic signed [15:0] w3; always_comb begin w3 = (~16'd3 - {16{a3[40]}}); if ((w0[36:6] >= 31'h43d0a7)) w3 = (~a3[26] ? 16'((a3) * 3) : ((w0[19:4] >> 2'(w1)) / 16'd62)); end
  logic signed [0:0] w4; assign w4 = w3[8];
  logic signed [15:0] w5; assign w5 = {16{(w3[6] ^ (((w2[34] | !a1[26]) && w1[0]) & (a1[60:57] > 4'(w4))))}};
  logic [99:0] w6; always_comb begin w6 = ((100'(a3) + {83'(a2), 17'(w2 >> 43)}) / 100'd9); if (w0[26]) w6 = ((100'(w2) << 2'(w1)) ^ ((100'(w1) - 100'((w1[0:0] != 1'h1))) | {(3'(w1) ^ w5[3:1]), 97'(w1)})); end
  logic signed [1:0] w7; always_comb begin w7 = (w4[0] ? (~{(w6[76:76] << 1), (w6[42] ? 1'(w0 >> 35) : w1[0:0])}) : {2{(w4[0] | ((^a1[9:7]) ~^ (a3[28:27] == w5[2:1])))}}); if ((w3[6:3] != 4'd11)) w7 = (a3[35:34] << 3); end
  logic [32:0] w8; always_comb begin w8 = ({33{!w1[0]}} ^ ({23'(a0), (10'h27e - 10'(a3 >> 43))} << 2)); if (w1[0]) w8 = 33'($unsigned(w0) >>> 3); end
  logic [15:0] w9; always_comb begin w9 = (~(16'(a0) ^ {(w3[6] ? 5'(w8 >> 17) : a1[6:2]), (~11'(a2))})); if (((!a3[46] & (&w2[12:9])) == w1[0])) w9 = {14'((w5[8] != (((~w3[5] && w8[28]) || !w7[1]) ^ (w0[17:12] != 6'd1)))), {(a0[5] ? w3[4:4] : {1{(!w5[9] ^ ((&a1[63:2]) != ~w7[0]))}}), w5[6:6]}}; end
  logic signed [0:0] w10; assign w10 = w6[27];
  assign ow1 = w1, ow2 = w2, ow4 = w4, ow5 = w5, ow6 = w6, ow8 = w8, ow9 = w9, ow10 = w10;
endmodule
