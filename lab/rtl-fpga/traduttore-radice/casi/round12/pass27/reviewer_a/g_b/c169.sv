//C clk=2
module c169(input clk, input [8:0] a0, input signed [8:0] a1, input [8:0] a2, input signed [30:0] a3, input signed [32:0] a4, input signed [69:0] a5, output logic [127:0] o0, output logic signed [30:0] o1, output logic signed [6:0] o2, output logic signed [14:0] o3, output logic signed [64:0] o4, output logic [127:0] o5, output logic [62:0] o6);
wire [6:0] w0 = a0 - a1;
wire signed [0:0] w1 = a5 >> a4;
wire [4:0] w2 = a4 * a2;
always_ff @(posedge clk) o0 <= a1[8:6];
wire [8:0] t4; assign t4 = {<<4{a0}};
always_comb if (((a0 > a4) << a1)) o1 = 65'((a5 >> w1)); else o1 = (2 ** w0);
wire [6:0] t6; assign t6 = {<<16{w0}};
wire [6:0] t7; assign t7 = {<<8{w0}};
assign o2 = t6;
always_comb case ((w2 ** w0)) 1: o3 = (40'd7 ** a2); w0: o3 = (a0 ^ w2); default: o3 = 128'((^w2 ? a5 : a1)); endcase
wire [8:0] t10; assign t10 = {<<16{a1}};
wire [69:0] t11; assign t11 = {<<24{a5}};
assign o4 = ((1'b1 ** a1) + ((a0 + a3) & (^a1 ? w1 : w2)));
always_ff @(posedge clk) o5 <= ({a5, a2} >> 19);
wire [8:0] t14; assign t14 = {<<2{a1}};
always_comb if (~(t14)) o6 = ((2 << w2) * $unsigned(a3)); else o6 = (63'(a1) * (-8'sd3 <<< a1));
endmodule
