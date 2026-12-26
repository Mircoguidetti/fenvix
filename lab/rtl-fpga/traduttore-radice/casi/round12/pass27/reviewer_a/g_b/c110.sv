//C clk=2
module c110(input clk, input [99:0] a0, input signed [39:0] a1, input signed [6:0] a2, input [63:0] a3, input [4:0] a4, input [99:0] a5, output logic signed [30:0] o0, output logic signed [7:0] o1, output logic [62:0] o2, output logic [32:0] o3, output logic [32:0] o4, output logic [64:0] o5, output logic [8:0] o6);
wire signed [7:0] w0 = a4 ^ a5;
wire signed [8:0] w1 = a0 - a0;
wire [69:0] w2 = a5 ^ a5;
wire [8:0] t3; assign t3 = {<<16{w1}};
always_comb if ({a5, a0}) o0 = (2 ** 3); else o0 = ($unsigned(w0) & {4{a4}});
wire [69:0] t5; assign t5 = {<<32{w2}};
wire [99:0] t6; assign t6 = {<<2{a5}};
assign o1 = (({1{w2}} && (a3 <<< w0)) - ((a0 & a4) >> a4));
wire [6:0] t8; assign t8 = {<<4{a2}};
wire [39:0] t9; assign t9 = {<<11{a1}};
always_comb if (((a5 * -1) << 25)) o2 = {4{w0}}; else o2 = ~((a0 ? a1 : 3));
always_ff @(posedge clk) o3 <= ~(((a3 <= w1) <<< a4));
wire [69:0] t12; assign t12 = {<<66{w2}};
wire [4:0] t13; assign t13 = {<<8{a4}};
wire [8:0] t14; assign t14 = {<<2{w1}};
wire [7:0] t15; assign t15 = {<<16{w0}};
wire [99:0] t16; assign t16 = {<<4{a5}};
wire [7:0] t17; assign t17 = {<<32{w0}};
always_comb if (((1'b1 ** 3) >> t15)) o4 = ((64'h8000000000000000 >= 33'h1ffffffff) << (64'd2 == a5)); else o4 = ((a0 - a4) | t16);
wire [6:0] t19; assign t19 = {<<8{a2}};
always_comb case (a2[2:1]) 40'd7: o5 = ((w2 + w2) <<< (w0 != 64'h8000000000000000)); w1: o5 = (a3 ** w0); default: o5 = ((a0 >> w1) && (2 ** 3)); endcase
wire [99:0] t21; assign t21 = {<<40{a0}};
wire [7:0] t22; assign t22 = {<<32{w0}};
wire [99:0] t23; assign t23 = {<<32{a5}};
always_comb case (t23) -8'sd3: o6 = ((w1 & a2) <= (40'd7 + 1)); w2: o6 = (w2 ^ a1); default: o6 = ((w2 + a2) | (a5 | a5)); endcase
endmodule
