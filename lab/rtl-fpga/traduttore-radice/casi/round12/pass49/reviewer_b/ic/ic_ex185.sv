//C clk=2
module ic_ex185(input clk, input [7:0] a0, input [31:0] a1, input [31:0] a2, input [2:0] a3, output [99:0] ow1, output [69:0] ow4, output [0:0] ow5);
  logic signed [69:0] w0; assign w0 = ({36'(a2), {(~7'(a3)), 27'((a3) + 13)}} ^ (70'($unsigned(a0) - 3) % 70'd75));
  logic [99:0] w1; always_ff @(posedge clk) w1 <= 100'(w0);
  logic [0:0] w2; always_comb begin w2 = (~a2[17] | (((a3[1] & w0[29]) && (a0[6] ^ !a0[3])) & ((a2[16] ? a0[6] : w1[1]) ^ (a0[0] ^ a0[1])))); if (((^a1[25:2]) & w1[57])) w2 = ((((~a0[6] ? a0[5:5] : w0[54:54]) | (~a3[2:2])) & 1'd1) + 1'((a0) + 1)); end
  logic [7:0] w3; always_ff @(posedge clk) w3 <= (8'd0 / 8'd85);
  logic [69:0] w4; always_ff @(posedge clk) w4 <= ((70'h6e73ee04831d35286 << w3[6:2]) << w3[4:0]);
  logic signed [0:0] w5; always_comb begin w5 = (((~&w2[0:0]) == w1[21]) & (((a2[22:21] != w1[12:11]) ~^ (w0[10] | w4[23])) & ((!w1[35] && a3[0]) | ~w0[29]))); if (((w2[0] | (~a2[27] != (a0[6] == w1[40]))) ? a1[9] : (((w2[0] != a3[1]) | (~|w4[43:42])) && (~a3[2] & w2[0])))) w5 = (~((~w1[72:72]) ^ {1{((~w4[47] || (~a0[1] & (w2[0:0] != 1'h0))) ^ (w1[86:7] != 80'd75722216))}})); end
  logic [99:0] w6; assign w6 = {(((75'(w2) ^ 75'(a1)) + 75'(w2)) ^ 75'(w4)), a1[29:5]};
  logic [0:0] w7; assign w7 = ((((!a1[18] ? ~w2[0] : !a0[1]) ^ !w1[2]) ? w4[37] : (~w1[77] == (~a2[27] | w2[0]))) ^ ~w2[0]);
  logic signed [4:0] w8; always_ff @(posedge clk) w8 <= {4'(a3), ((((a1[12:4] >= 9'd175) ? 1'(w4 >> 69) : w4[4:4]) ^ ((~^w6[25:5]) ? w5[0:0] : w7[0:0])) >>> 0)};
  logic [31:0] w9; always_comb begin w9 = {32{!a2[17]}}; if ((w2[0] ~^ (w7[0:0] > 1'd1))) w9 = ({{8'($unsigned(w1) + 4), (22'd1 & 22'(w8))}, (2'(w2) + 2'($signed(w1) + 3))} ^ ((w1[49:18] | 32'(w2)) % 32'd55)); end
  assign ow1 = w1, ow4 = w4, ow5 = w5;
endmodule
