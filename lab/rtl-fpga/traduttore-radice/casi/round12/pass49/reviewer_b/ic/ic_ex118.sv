//C clk=2
module ic_ex118(input clk, input signed [31:0] a0, input [6:0] a1, input [6:0] a2, input signed [32:0] a3, output [63:0] ow2, output [0:0] ow3, output [63:0] ow6, output [7:0] ow8);
  logic signed [1:0] w0; assign w0 = (a1[3:2] & (~2'(a1 >> 4)));
  logic [31:0] w1; always_comb begin w1 = (({15'((w0[0] & (a1[0] & ((!a1[4] && a2[3]) == (a1[2] | !w0[1]))))), (17'(w0) + a0[23:7])} >> 17) >>> 11); if ((a0[11] == ((a0[23:11] > 13'd5660) == (~a1[0] | a0[19])))) w1 = (((a1[5:4] <= w0[1:0]) ? !a3[4] : (!a1[2] == a1[4])) ? 32'hdf8de32 : ((32'd938819265 >> a2[4:0]) | ((!a0[4] || (a1[3:1] > a3[26:24])) ? 32'(a3 >> 0) : {15'(a2), 17'(a2)}))); end
  logic [63:0] w2; assign w2 = {64{a1[2]}};
  logic [0:0] w3; always_comb begin w3 = !w2[33]; if (a1[3]) w3 = ((~a2[6] != ((w1[29:3] != {27{1'b1}}) && ((a3[6:0] > {7{1'b1}}) & a1[3]))) ? ((1'(!w1[17]) << 1) & (1'(((w2[61] ? (&a3[31:26]) : a1[6]) != (!a2[2] | (^a0[30:0])))) % 1'd1)) : ((a3[31:4] == 28'(a2)) ? 1'($signed(w1) - 1) : 1'((w0) + 3))); end
  logic signed [4:0] w4; assign w4 = (w1[20:16] >> a2[6:2]);
  logic [32:0] w5; always_ff @(posedge clk) w5 <= {33{((w3[0] ? a1[6] : ~w2[53]) ^ w0[1])}};
  logic signed [63:0] w6; always_comb begin w6 = 64'(a0); if ((w0[0] | ((~a1[1] | ~w0[1]) ~^ !w4[4]))) w6 = (~({64{!a0[4]}} & ((64'(w4) & 64'd596295190) + (64'(a3) ^ 64'(a2))))); end
  logic signed [39:0] w7; assign w7 = 40'($unsigned(a3) >>> 3);
  logic signed [7:0] w8; always_ff @(posedge clk) w8 <= {a0[16:10], a1[3:3]};
  logic [1:0] w9; assign w9 = (-((((~2'd3 % 2'd1) & {w6[11:11], a3[22:22]}) << 5'(w0))));
  assign ow2 = w2, ow3 = w3, ow6 = w6, ow8 = w8;
endmodule
