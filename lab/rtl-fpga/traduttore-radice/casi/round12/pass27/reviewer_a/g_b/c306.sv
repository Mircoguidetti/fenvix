//C clk=2
module c306(input clk, input [31:0] a0, input signed [6:0] a1, input [14:0] a2, input [63:0] a3, input signed [62:0] a4, input [31:0] a5, output logic [64:0] o0, output logic signed [62:0] o1, output logic signed [39:0] o2, output logic [14:0] o3, output logic [127:0] o4, output logic [14:0] o5, output logic signed [7:0] o6);
wire [95:0] w0 = a1 + a0;
wire signed [7:0] w1 = a1 ^ a4;
wire [69:0] w2 = a5 ^ a5;
wire [62:0] t3; assign t3 = {<<{a4}};
always_comb case ((w0 && 2)) -8'sd3: o0 = ((a4 <<< a5) - (1'b1 >> w2)); a5: o0 = (2 ** w1); default: o0 = (t3 ^ (|w0 ? a5 : w2)); endcase
wire [31:0] t5; assign t5 = {<<8{a5}};
wire [63:0] t6; assign t6 = {<<40{a3}};
wire [6:0] t7; assign t7 = {<<{a1}};
always_comb case ((w0 >>> a0)) 8'sd5: o1 = ((a0 * a5) - (a2 ^ 2)); a3: o1 = $countones(a0); default: o1 = ((40'd7 ? a5 : 40'd7) ** a5); endcase
wire [62:0] t9; assign t9 = {<<16{a4}};
always_ff @(posedge clk) o2 <= (1'b1 ** $unsigned(w2));
wire [7:0] t11; assign t11 = {<<8{w1}};
wire [7:0] t12; assign t12 = {<<12{w1}};
always_comb if (((1 ? a4 : 3) != (a5 + 40'd7))) o3 = ((w0 * w2) + (33'h1ffffffff & a4)); else o3 = ((40'd7 | 33'h1ffffffff) & (a3 || a4));
wire [6:0] t14; assign t14 = {<<{a1}};
assign o4 = t14;
wire [69:0] t16; assign t16 = {<<2{w2}};
wire [31:0] t17; assign t17 = {<<2{a0}};
wire [14:0] t18; assign t18 = {<<44{a2}};
assign o5 = t16;
wire [31:0] t20; assign t20 = {<<2{a5}};
wire [6:0] t21; assign t21 = {<<4{a1}};
assign o6 = t20;
endmodule
