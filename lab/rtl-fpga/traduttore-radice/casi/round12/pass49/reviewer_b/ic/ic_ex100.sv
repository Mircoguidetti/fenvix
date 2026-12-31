//C clk=2
module ic_ex100(input clk, input signed [127:0] a0, input [7:0] a1, input [127:0] a2, input [15:0] a3, output [31:0] ow0, output [99:0] ow2, output [0:0] ow3, output [4:0] ow7, output [31:0] ow9, output [69:0] ow11, output [39:0] ow12, output [31:0] ow13);
  logic signed [31:0] w0; always_ff @(posedge clk) w0 <= ((((-(32'(a0 >> 0))) - (32'(a1) - a2[121:90])) >> a1[5:1]) & (~(a2[34:3] | {32{!a0[110]}})));
  logic signed [39:0] w1; assign w1 = a0[100:61];
  logic [99:0] w2; always_comb begin w2 = (((a2[103:4] >>> 100) << 25) ^ ((~100'(a1)) + (-(100'(w0))))); if (~w0[16]) w2 = (((a0[95:93] != 3'h4) == (!w0[16] || !a0[107])) ? ((~(a0[105:6] >> 52)) ^ (((~&w1[1:0]) || a2[20]) ? {91'(a3), 9'(a1)} : (((a3[12:2] >= w0[25:15]) != a0[101]) ? 100'(a1) : 100'd1))) : (({a0[96:3], ~6'd0} >> 11) | 100'(a1))); end
  logic [0:0] w3; always_ff @(posedge clk) w3 <= ((1'(a0 >> 93) < 1'd0) ? (~a1[7] ~^ !a1[1]) : ((~&a0[52:47]) | (~|31'(w0 >> 0))));
  logic [32:0] w4; always_comb begin w4 = (33'(w3) >>> 21); if (((!w1[16] & a3[9]) | (&a1[4:4]))) w4 = (33'(a1) >> 27); end
  logic [7:0] w5; assign w5 = (~8'(w3));
  logic [32:0] w6; assign w6 = 33'(w5);
  logic signed [4:0] w7; always_ff @(posedge clk) w7 <= ((5'(a1 >> 3) << w6[17:11]) >> 5);
  logic signed [4:0] w8; assign w8 = (5'(w3) >> a2[98:92]);
  logic [31:0] w9; always_ff @(posedge clk) w9 <= (32'(w8[2]) ^ 32'(a1));
  logic [63:0] w10; assign w10 = (~(((~64'd3 % 64'd51) % 64'd92) & {64{~a1[3]}}));
  logic [69:0] w11; assign w11 = {70{(!w1[28] || w4[8])}};
  logic [39:0] w12; assign w12 = ((-(40'(w4))) >> w8[4:3]);
  logic [31:0] w13; always_comb begin w13 = {{31{w9[28]}}, (1'(w7 >> 4) | ((16'(w0 >> 10) <= 16'd1) ? w8[3:3] : 1'(w5 >> 5)))}; if (~a2[47]) w13 = (-((32'(w3) << w10[8:2]))); end
  assign ow0 = w0, ow2 = w2, ow3 = w3, ow7 = w7, ow9 = w9, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
