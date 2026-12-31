//C clk=2
module ic_ex38(input clk, input [127:0] a0, input [15:0] a1, input signed [62:0] a2, input signed [89:0] a3, output [63:0] ow0, output [63:0] ow1, output [39:0] ow2, output [32:0] ow4, output [0:0] ow6);
  logic signed [63:0] w0; always_comb begin w0 = (64'd334477869 & {64{(a3[80:49] < 32'd1)}}); if (!a3[68]) w0 = {a0[88:88], (a3[74:12] + {36'((a2) + 1), 27'(a2 >> 14)})}; end
  logic [63:0] w1; always_ff @(posedge clk) w1 <= {64{(!a0[114] | (!a3[4] || a0[79]))}};
  logic signed [39:0] w2; assign w2 = a0[109:70];
  logic [7:0] w3; always_ff @(posedge clk) w3 <= ((~^a2[45:43]) ? 8'(a1 >> 6) : (((8'(w2 >> 21) + ~8'd2) & a1[15:8]) & {8{a2[38]}}));
  logic [32:0] w4; always_ff @(posedge clk) w4 <= {(18'd0 + a2[37:20]), {(-(w2[39:33])), 8'((w2[6:4] != w3[4:2]))}};
  logic [15:0] w5; assign w5 = ((((w4[8:2] > a1[9:3]) ? w4[20] : !w1[38]) & !a1[0]) ? {15'(a1 >> 1), (~a0[111] ? ((~^7'(w3 >> 0)) ? ~1'd1 : w3[0:0]) : (~1'd1 | 1'(w0 >> 34)))} : {{{6{(w2[30] ? (w2[12:12] != 1'd1) : (~^a0[107:0]))}}, (~w2[27:26])}, {8{~w2[11]}}});
  logic [0:0] w6; always_comb begin w6 = ((w5[13:10] == a1[4:1]) | (~|a1[15:0])); if ((w4[21:21] >= 1'(w4 >> 22))) w6 = (1'(a3 >> 47) & (((1'(a0 >> 116) % 1'd1) / 1'd1) >> 0)); end
  logic [99:0] w7; always_comb begin w7 = ({85'(w1), (w0[41] ? 15'(a3[62]) : (-(15'(w0 >> 35))))} & (w4[2] ? ((a0[115:16] >> 38) << 40) : ((100'(w6) >> 98) >> 46))); if (w1[60]) w7 = 100'((w5) * 1); end
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow4 = w4, ow6 = w6;
endmodule
