//C clk=2
module c106(input clk, input [63:0] a0, input signed [99:0] a1, input [15:0] a2, input signed [63:0] a3, input signed [6:0] a4, input [15:0] a5, output logic [95:0] o0, output logic signed [99:0] o1, output logic [39:0] o2, output logic [127:0] o3, output logic [32:0] o4, output logic signed [8:0] o5, output logic [2:0] o6);
wire signed [63:0] w0 = a0 * a1;
wire signed [30:0] w1 = a5 >> a0;
wire [127:0] w2 = a3 ^ w1;
wire [15:0] t3; assign t3 = {<<16{a2}};
always_ff @(posedge clk) o0 <= (a3 ** $unsigned(a4));
wire [99:0] t5; assign t5 = {<<2{a1}};
always_comb case ((2 ** $unsigned(a3))) 1: o1 = {1{w1}}; a5: o1 = (64'h8000000000000000 & -1); default: o1 = t5; endcase
wire [15:0] t7; assign t7 = {<<26{a2}};
always_comb if (((2 ** a4) <<< a2)) o2 = ((2 ** w0) & {w2, a5}); else o2 = ((2 ** 2) > (a0 ** 3));
wire [15:0] t9; assign t9 = {<<34{a5}};
wire [127:0] t10; assign t10 = {<<16{w2}};
always_comb if (((1 | w0) || w0[11:8])) o3 = t10; else o3 = a0[28:9];
assign o4 = $unsigned((!a0 ? {4{w2}} : (1 >>> w1)));
wire [99:0] t13; assign t13 = {<<40{a1}};
wire [127:0] t14; assign t14 = {<<4{w2}};
always_ff @(posedge clk) o5 <= t13;
wire [30:0] t16; assign t16 = {<<4{w1}};
wire [15:0] t17; assign t17 = {<<32{a2}};
wire [6:0] t18; assign t18 = {<<57{a4}};
always_ff @(posedge clk) o6 <= (($unsigned(w0) <<< 4) * ((w1 == 1) != (w0 ? a2 : a1)));
endmodule
