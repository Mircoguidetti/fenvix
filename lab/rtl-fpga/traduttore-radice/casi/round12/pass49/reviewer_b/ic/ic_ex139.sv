//C clk=2
module ic_ex139(input clk, input [6:0] a0, input [6:0] a1, input [30:0] a2, input [64:0] a3, output [4:0] ow1, output [0:0] ow2, output [31:0] ow3, output [63:0] ow4, output [63:0] ow5, output [99:0] ow8);
  logic [69:0] w0; assign w0 = 70'(a3);
  logic [4:0] w1; assign w1 = ((5'(a1[0]) | ({5{(~&a2[9:7])}} ^ {a3[16:15], a3[49:47]})) | ((((!a2[12] ^ !a0[2]) ? a3[54:50] : 5'(a2 >> 24)) & (-(a1[5:1]))) & (~(a0[5:1] >> 5))));
  logic [0:0] w2; assign w2 = (w1[4:0] == 5'h5);
  logic [31:0] w3; assign w3 = ({{25{(!w2[0] ^ (~&a2[19:13]))}}, (a1[6:0] + ((~w1[0] || w0[20]) ? 7'(a2 >> 12) : a0[6:0]))} >>> w0[27:26]);
  logic [63:0] w4; always_comb begin w4 = {(~35'd2 ^ ({32'd0, 3'(a0 >> 0)} | 35'd0)), ((^a3[64:45]) ? (((^4'(w1 >> 1)) != (~^a2[8:5])) ? (w3[2] ? 29'(w3 >> 3) : w3[31:3]) : (29'(w2) | ~29'd2)) : ({a1[6:0], 22'(a0)} % 29'd86))}; if ((a0[6:3] < w0[11:8])) w4 = {((a1[4:0] % 5'd12) ^ ({5{~w0[33]}} - 5'(a1 >> 2))), 59'(w2)}; end
  logic [63:0] w5; always_ff @(posedge clk) w5 <= (64'd0 | {(a2[14:2] >>> a0[6:0]), w0[52:2]});
  logic [7:0] w6; assign w6 = (8'(a0[3]) & 8'(w1));
  logic signed [0:0] w7; always_comb begin w7 = (w4[38:26] >= 13'h9e1); if (((~w3[26] | ~a1[4]) ~^ (w3[31:0] <= w5[48:17]))) w7 = {1{((|1'(w1 >> 4)) & ((w2[0] ^ ~w2[0]) || ~w6[0]))}}; end
  logic signed [99:0] w8; assign w8 = 100'($signed(a1) >>> 50);
  assign ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow8 = w8;
endmodule
