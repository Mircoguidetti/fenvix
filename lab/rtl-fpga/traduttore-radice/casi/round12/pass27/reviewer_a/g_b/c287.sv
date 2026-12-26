//C clk=2
module c287(input clk, input signed [2:0] a0, input [39:0] a1, input [30:0] a2, input [2:0] a3, input [32:0] a4, input [15:0] a5, output logic signed [99:0] o0, output logic signed [62:0] o1, output logic signed [63:0] o2, output logic [16:0] o3, output logic signed [8:0] o4, output logic signed [64:0] o5, output logic signed [6:0] o6);
wire [47:0] w0 = a1 - a1;
wire [39:0] w1 = a3 - a4;
wire [62:0] w2 = a5 ^ a3;
wire [47:0] t3; assign t3 = {<<{w0}};
assign o0 = (((-1 + a4) * (a0 ^ a0)) & (40'd7 ** 3));
wire [62:0] t5; assign t5 = {<<{w2}};
always_comb if (((a1 | w2) >> 44)) o1 = ((33'h1ffffffff ** 3) << a0); else o1 = ((-1 - w1) <<< (33'h1ffffffff ** 3));
wire [62:0] t7; assign t7 = {<<2{w2}};
assign o2 = ((^w1 ? (a1 | 33'h1ffffffff) : (a5 >>> a3)) | (|a4 ? (a0 & 3) : (a4 || a1)));
wire [2:0] t9; assign t9 = {<<4{a3}};
always_comb case (~(w2)) -8'sd3: o3 = $unsigned(16'(a4)); a2: o3 = $countones(w1); default: o3 = ((a0 + a2) + (w2 > w2)); endcase
wire [15:0] t11; assign t11 = {<<4{a5}};
always_comb case ($unsigned(a2)) 33'h1ffffffff: o4 = ((a2 | a1) | t11); w0: o4 = (a3 <<< 7); default: o4 = ((32'hffffffff <<< 25) - 3'(a5)); endcase
wire [30:0] t13; assign t13 = {<<40{a2}};
wire [32:0] t14; assign t14 = {<<4{a4}};
assign o5 = ((w1[3:3] * (a2 & a5)) | ((^a1 ? 3 : a3) * t13));
assign o6 = 9'((|a1 ? (a0 + a2) : (w2 | w0)));
endmodule
