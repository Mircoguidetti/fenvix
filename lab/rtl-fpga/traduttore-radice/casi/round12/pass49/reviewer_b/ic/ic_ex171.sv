//C clk=2
module ic_ex171(input clk, input [89:0] a0, input [6:0] a1, input signed [63:0] a2, input signed [32:0] a3, output [1:0] ow1, output [99:0] ow3, output [7:0] ow7, output [39:0] ow8, output [0:0] ow10);
  logic [31:0] w0; always_comb begin w0 = ((~((~32'h513714e2) & a0[86:55])) >>> a1[6:5]); if (!a3[5]) w0 = (-(((-((~32'd3 << 24))) | {(18'(a3 >> 6) ^ 18'(a1)), {14{(~a3[29] ? (~&1'(a2 >> 58)) : ~a1[3])}}}))); end
  logic signed [1:0] w1; always_comb begin w1 = ((({a2[19:19], a1[5:5]} & (a1[1] ? a2[5:4] : 2'd1)) / 2'd1) & 2'($unsigned(a1) + 1)); if (!a0[46]) w1 = {2{1'b1}}; end
  logic [15:0] w2; assign w2 = 16'd1;
  logic [99:0] w3; always_comb begin w3 = (~{(-({~69'd3, a3[25:24]})), {29{((!a1[2] == (~^w0[15:14])) & ((~w0[0] ^ !w0[10]) | (a2[3] ^ w0[23])))}}}); if (!w0[4]) w3 = {(((~22'(a1)) << 3) >>> a3[24:20]), {(-((~74'd1 << 1))), (~a3[5:2])}}; end
  logic [15:0] w4; assign w4 = (~16'(a2[22]));
  logic [32:0] w5; always_ff @(posedge clk) w5 <= (((33'(a1) & (a3[32:0] >>> a3[21:20])) | {33{((w4[15:1] < a3[21:7]) | ~a3[14])}}) - (~(~{21'(w1), 12'(w1)})));
  logic [0:0] w6; always_ff @(posedge clk) w6 <= (~&15'(w2 >> 0));
  logic [7:0] w7; assign w7 = (a2[25:18] << 5'(w1));
  logic [39:0] w8; assign w8 = (-(40'(w0)));
  logic [0:0] w9; always_ff @(posedge clk) w9 <= (w1[1:0] != 2'd1);
  logic signed [0:0] w10; assign w10 = ~w6[0];
  assign ow1 = w1, ow3 = w3, ow7 = w7, ow8 = w8, ow10 = w10;
endmodule
