//C clk=2
module c219(input clk, input signed [62:0] a0, input signed [64:0] a1, input signed [30:0] a2, input signed [15:0] a3, input signed [8:0] a4, input [14:0] a5, output logic [62:0] o0, output logic [62:0] o1, output logic signed [6:0] o2, output logic signed [62:0] o3, output logic signed [4:0] o4, output logic [62:0] o5, output logic [64:0] o6);
wire signed [99:0] w0 = a5 - a5;
wire signed [1:0] w1 = a2 >> a2;
wire signed [0:0] w2 = a0 * a4;
wire [30:0] t3; assign t3 = {<<40{a2}};
always_comb case ((a2 <<< 53)) 3: o0 = ({2{a2}} <<< w1); a4: o0 = (33'h1ffffffff != w0); default: o0 = (2 ** 3); endcase
wire [99:0] t5; assign t5 = {<<{w0}};
wire [30:0] t6; assign t6 = {<<35{a2}};
wire [1:0] t7; assign t7 = {<<8{w1}};
always_ff @(posedge clk) o1 <= (&a4 ? (^w2 ? t6 : $unsigned(a3)) : t7);
assign o2 = (((w2 << a1) ^ (w1 >> w2)) * (a4 ** 3));
wire [14:0] t10; assign t10 = {<<40{a5}};
always_comb case ((w2 ? w1 : a4)) 33'h1ffffffff: o3 = (w2 ^ 40'(33'h1ffffffff)); w1: o3 = (-1 & a1); default: o3 = (!a1 ? $signed(a4) : (w2 && a5)); endcase
always_comb if (((w1 < w0) > (3 << 47))) o4 = ((a0 != 3) == (0 ** w2)); else o4 = ((2 ** w2) << 30);
wire [15:0] t13; assign t13 = {<<2{a3}};
wire [0:0] t14; assign t14 = {<<40{w2}};
wire [15:0] t15; assign t15 = {<<4{a3}};
assign o5 = ($countones(w2) | ((a4 | a5) - 64'(a4)));
always_ff @(posedge clk) o6 <= (($unsigned(w0) * (1'b1 > a1)) ^ ((a3 | 3) || &(2)));
endmodule
