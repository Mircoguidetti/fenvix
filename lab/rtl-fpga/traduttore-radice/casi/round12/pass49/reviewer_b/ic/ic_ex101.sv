//C clk=2
module ic_ex101(input clk, input [63:0] a0, input signed [89:0] a1, input signed [6:0] a2, input [62:0] a3, output [39:0] ow0, output [31:0] ow1, output [1:0] ow3, output [69:0] ow4, output [31:0] ow5, output [99:0] ow6, output [32:0] ow9, output [32:0] ow11, output [63:0] ow12);
  logic [39:0] w0; assign w0 = 40'(a2);
  logic signed [31:0] w1; assign w1 = {~28'd3, a2[6:3]};
  logic [7:0] w2; always_ff @(posedge clk) w2 <= {8{a3[22]}};
  logic signed [1:0] w3; always_comb begin w3 = 2'(a1[73]); if (w1[4]) w3 = a3[18:17]; end
  logic [69:0] w4; assign w4 = 70'(w1);
  logic [31:0] w5; assign w5 = (32'(a0 >> 19) >>> a0[3:2]);
  logic [99:0] w6; assign w6 = (((~a1[10] ? 100'(w0) : (100'(w3) >> w2[6:2])) >>> 5'(w3)) + 100'($unsigned(w4) * 50));
  logic [0:0] w7; always_comb begin w7 = ~w1[13]; if ((a1[32:19] != 14'd0)) w7 = ((w3[1] ? (~w0[15:15]) : (!a1[9] ? (a3[10] ? a1[9:9] : a0[18:18]) : (w5[19:19] & w3[1:1]))) & 1'((w0) + 0)); end
  logic [99:0] w8; assign w8 = (~100'd769283909);
  logic [32:0] w9; always_comb begin w9 = {24'(w2), (~((9'(w7) / 9'd21) / 9'd29))}; if ((~^w7[0:0])) w9 = 33'd1; end
  logic [1:0] w10; assign w10 = (w9[5] ? ((a1[73:70] > 4'd1) ? {1'(w9 >> 24), (~1'(w9 >> 12))} : w5[14:13]) : (((~w0[35] ? !w3[1] : (w6[81:81] == {1{1'b1}})) ? 2'd1 : w1[13:12]) ^ ((a1[81] ? 2'(w9 >> 1) : w2[4:3]) - (2'h2 + 2'd1))));
  logic signed [32:0] w11; assign w11 = (33'((w6) - 1) ^ (33'(w1) / 33'd50));
  logic [63:0] w12; always_ff @(posedge clk) w12 <= ({{(w9[26:15] | 12'd3641), (~a3[14:6])}, w6[46:4]} + ((a0[63:0] << w8[2:1]) ^ 64'(w10)));
  assign ow0 = w0, ow1 = w1, ow3 = w3, ow4 = w4, ow5 = w5, ow6 = w6, ow9 = w9, ow11 = w11, ow12 = w12;
endmodule
