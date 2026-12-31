//C clk=2
module ic_ex68(input clk, input signed [15:0] a0, input [62:0] a1, input signed [31:0] a2, input [0:0] a3, output [69:0] ow0, output [7:0] ow4, output [7:0] ow5);
  logic [69:0] w0; always_comb begin w0 = 70'(a0); if (((1'(a0 >> 1) >= 1'd0) ~^ (a0[5:3] <= 3'd0))) w0 = 70'(a1); end
  logic signed [69:0] w1; always_ff @(posedge clk) w1 <= ({({a1[19:5], 3'(a3)} & (18'(a3) >>> 3)), 52'ha13ce2a2251ee} >>> 45);
  logic [31:0] w2; assign w2 = {24'd0, (!a3[0] ? (-(8'(w0[12]))) : 8'((a3) >>> 3))};
  logic [0:0] w3; always_comb begin w3 = a0[12]; if ((w1[58:50] != 9'(a3))) w3 = 1'(a2 >> 25); end
  logic [7:0] w4; assign w4 = (((((w2[27] == w1[10]) == a0[4]) ? 8'($unsigned(w3) >>> 1) : 8'(a3)) - (((a2[8:6] == 3'(a2 >> 0)) & (((~a0[0] | ~w0[14]) | (w1[65] ^ ~a0[10])) || !w0[25])) ? (~w0[67:60]) : (8'(w2 >> 5) >> 0))) - (((&w1[16:13]) ? ((a2[1] == (w2[14] || !w3[0])) & (~w1[62] | (w1[69:0] > 70'h349d96759b97b419f7))) : ~w0[34]) ? 8'($signed(a0) + 1) : ({8{w0[66]}} >>> w0[52:46])));
  logic signed [7:0] w5; always_comb begin w5 = a0[9:2]; if (!w0[21]) w5 = 8'(a2 >> 13); end
  assign ow0 = w0, ow4 = w4, ow5 = w5;
endmodule
