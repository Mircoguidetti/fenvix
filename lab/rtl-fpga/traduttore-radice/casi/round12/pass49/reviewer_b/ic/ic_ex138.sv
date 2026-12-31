//C clk=2
module ic_ex138(input clk, input signed [127:0] a0, input [0:0] a1, input [6:0] a2, input [127:0] a3, output [4:0] ow1, output [4:0] ow3, output [7:0] ow5, output [0:0] ow6, output [69:0] ow7, output [32:0] ow9);
  logic [15:0] w0; assign w0 = ((16'(a1) >> 5) | 16'($signed(a3) - 1));
  logic [4:0] w1; always_comb begin w1 = {(~a1[0] ? (~(!a2[0] ? a0[92:91] : 2'(w0 >> 0))) : (~((!a3[0] || a1[0]) ? a2[4:3] : 2'd0))), (((a0[33] && (~^a2[6:1])) ? a0[125:123] : (a3[45:43] & 3'd1)) & (3'(a1) >>> 1))}; if (((a0[87] | (!w0[3] | (a1[0:0] != w0[4:4]))) | (|a3[11:5]))) w1 = {(a3[62] ? 3'd0 : 3'($unsigned(a3) * 3)), 2'(a3 >> 58)}; end
  logic signed [63:0] w2; always_comb begin w2 = {(a3[64:9] | (-((((^w0[6:5]) & ((a3[116:100] == 17'd0) | (!a0[4] != (!a3[41] ? !a2[6] : a3[43])))) ? 56'(a1) : 56'(a2))))), (8'((|a2[6:1])) / 8'd18)}; if ((!w0[10] != ~a2[2])) w2 = {{43{a3[29]}}, 21'($signed(a2) >>> 3)}; end
  logic [4:0] w3; assign w3 = w1[4:0];
  logic [69:0] w4; always_comb begin w4 = {70{(a1[0] ? (~|1'(a2 >> 5)) : (((~w2[36] ^ ~w0[7]) ^ (a2[0] ~^ !a0[48])) ? (~^w0[9:6]) : w1[4]))}}; if ((~|a0[53:47])) w4 = (({(51'(w0) | 51'(w0)), (~w2[35:17])} | 70'h3d3b35f287fa48822d) ^ (((~a2[6] ^ ~a2[0]) ? (70'(w3) & 70'(w1)) : a0[74:5]) << 67)); end
  logic [7:0] w5; assign w5 = (8'($unsigned(w2) - 4) | {6'(w3), a2[2:1]});
  logic [0:0] w6; always_ff @(posedge clk) w6 <= ((((^4'(w0 >> 1)) | (a1[0:0] <= 1'd0)) | a3[119]) == (!a1[0] & w3[3]));
  logic signed [69:0] w7; assign w7 = 70'(w5);
  logic [31:0] w8; always_comb begin w8 = {32{((w7[69:3] >= 67'(a3 >> 26)) ^ ~w6[0])}}; if (w0[2]) w8 = (((32'(w1) << 5'(a1)) ^ ((~a1[0] ? a3[57:26] : w4[32:1]) >> a2[6:0])) >> 14); end
  logic signed [32:0] w9; always_comb begin w9 = {{w6[0:0], {2'h3, (8'(w0 >> 3) >> w7[60:59])}}, {22{(w2[11:5] == 7'd14)}}}; if ((&w1[2:0])) w9 = ~33'd1; end
  assign ow1 = w1, ow3 = w3, ow5 = w5, ow6 = w6, ow7 = w7, ow9 = w9;
endmodule
