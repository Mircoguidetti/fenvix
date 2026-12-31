//C clk=2
module ic_ex13(input clk, input signed [63:0] a0, input signed [7:0] a1, input signed [64:0] a2, input [63:0] a3, output [4:0] ow2, output [4:0] ow4, output [99:0] ow5, output [15:0] ow6, output [69:0] ow11, output [15:0] ow12);
  logic signed [15:0] w0; always_comb begin w0 = (((a1[3] ? 16'(a1) : a0[36:21]) >>> 4) + {16{!a1[1]}}); if (((^a2[62:41]) ^ ((a0[5] || !a0[61]) && ((&a1[4:1]) & (a0[57] | a3[10]))))) w0 = (16'(a3 >> 4) >>> 5'(a0 >> 12)); end
  logic [1:0] w1; always_comb begin w1 = (2'(a0 >> 44) | a2[8:7]); if ((~w0[9] == (|a0[42:22]))) w1 = a3[38:37]; end
  logic [4:0] w2; assign w2 = (~5'(w1));
  logic [63:0] w3; always_comb begin w3 = a2[63:0]; if (~w0[11]) w3 = a2[64:1]; end
  logic signed [4:0] w4; always_ff @(posedge clk) w4 <= 5'd0;
  logic [99:0] w5; always_comb begin w5 = (~((100'(a3) >>> w2[4:0]) + 100'(w1))); if ((w4[1] | a2[40])) w5 = (~(((100'(w3) ^ 100'(w4)) + {82'(a1), 18'(w1)}) << 11)); end
  logic signed [15:0] w6; assign w6 = {16{((w1[1:1] > {1{1'b1}}) ? a3[2] : (4'(a3 >> 50) != w2[4:1]))}};
  logic [31:0] w7; assign w7 = (32'(w1) << 32);
  logic signed [39:0] w8; assign w8 = (~40'($signed(w7) >>> 3));
  logic [63:0] w9; always_comb begin w9 = ((|w4[4:2]) ? 64'((a3) - 3) : ((~64'(w6)) | {64{a0[53]}})); if (w5[64]) w9 = 64'(w2); end
  logic signed [0:0] w10; always_comb begin w10 = (&w6[10:0]); if (((a3[7] == (w0[4] && !w1[0])) == (~a1[6] == (w9[25:18] == w7[19:12])))) w10 = (w2[2] ? (1'($signed(w4) >>> 0) % 1'd1) : (w7[18:18] - 1'($unsigned(w8) >>> 0))); end
  logic signed [69:0] w11; assign w11 = (~(70'(a3) >> 63));
  logic [15:0] w12; assign w12 = (-((a2[47:32] >>> w11[39:35])));
  assign ow2 = w2, ow4 = w4, ow5 = w5, ow6 = w6, ow11 = w11, ow12 = w12;
endmodule
