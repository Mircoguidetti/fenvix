//C clk=2
module c318(input clk, input signed [4:0] a0, input signed [63:0] a1, input signed [39:0] a2, input [31:0] a3, input [95:0] a4, input signed [6:0] a5, output logic [62:0] o0, output logic [0:0] o1, output logic signed [6:0] o2, output logic [16:0] o3, output logic signed [64:0] o4, output logic [63:0] o5, output logic signed [31:0] o6);
wire signed [64:0] w0 = a1 - a2;
wire [31:0] w1 = w0 + a0;
wire signed [4:0] w2 = a0 * a1;
wire [31:0] t3; assign t3 = {<<40{a3}};
always_comb case ((a4 >> a5)) 64'h8000000000000000: o0 = ((w0 ** 2) ** a3); a1: o0 = (a2 <= 33'h1ffffffff); default: o0 = (!(a1) & (a2 >= 64'h8000000000000000)); endcase
assign o1 = (({a4, a1} >> a2) - ((a3 || 1'b1) + (a0 || a5)));
wire [39:0] t6; assign t6 = {<<4{a2}};
wire [4:0] t7; assign t7 = {<<40{w2}};
wire [64:0] t8; assign t8 = {<<8{w0}};
always_comb if (w0[0:0]) o2 = ((a5 >>> w0) >>> a0); else o2 = (t8 & (33'h1ffffffff | a2));
always_comb case ((a5 == 32'hffffffff)) 1: o3 = ((2 && a3) <= (a3 ^ a5)); w1: o3 = (33'h1ffffffff + 8'sd5); default: o3 = ((3 - a2) >> 5); endcase
assign o4 = {a2, a0};
wire [64:0] t12; assign t12 = {<<32{w0}};
wire [31:0] t13; assign t13 = {<<32{w1}};
wire [39:0] t14; assign t14 = {<<7{a2}};
assign o5 = (((33'h1ffffffff >>> w2) <<< a4) ^ w0[60:44]);
wire [39:0] t16; assign t16 = {<<8{a2}};
assign o6 = (~((a4 * a4)) < (~(a4) ^ $unsigned(a3)));
endmodule
