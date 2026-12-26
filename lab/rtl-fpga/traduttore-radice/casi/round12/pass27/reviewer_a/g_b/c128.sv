//C clk=2
module c128(input clk, input [95:0] a0, input [64:0] a1, input signed [4:0] a2, input [15:0] a3, input [63:0] a4, input signed [64:0] a5, output logic signed [63:0] o0, output logic [99:0] o1, output logic [15:0] o2, output logic signed [15:0] o3, output logic [15:0] o4, output logic [14:0] o5, output logic [8:0] o6);
wire signed [127:0] w0 = a4 ^ a3;
wire signed [1:0] w1 = a3 - a3;
wire signed [69:0] w2 = a3 * a3;
wire [4:0] t3; assign t3 = {<<40{a2}};
wire [15:0] t4; assign t4 = {<<{a3}};
always_comb if (((0 ^ w0) * (33'h1ffffffff ** a2))) o0 = t3; else o0 = ((a4 ^ a5) ^ {1{w0}});
wire [95:0] t6; assign t6 = {<<34{a0}};
assign o1 = (((a0 - a4) <= {3{w0}}) & ((64'h8000000000000000 ^ w1) != ^(40'd7)));
always_ff @(posedge clk) o2 <= {a4, a2};
wire [69:0] t9; assign t9 = {<<{w2}};
wire [127:0] t10; assign t10 = {<<4{w0}};
wire [15:0] t11; assign t11 = {<<4{a3}};
assign o3 = (((a1 | 64'h8000000000000000) - (33'h1ffffffff * a3)) & ((a2 > a0) >> a2));
wire [64:0] t13; assign t13 = {<<32{a5}};
wire [127:0] t14; assign t14 = {<<16{w0}};
wire [64:0] t15; assign t15 = {<<4{a1}};
assign o4 = ((!w2 ? t13 : t14) << ((64'h8000000000000000 ** 3) ** 2));
wire [64:0] t17; assign t17 = {<<4{a5}};
wire [15:0] t18; assign t18 = {<<32{a3}};
assign o5 = ({1{a3}} + $unsigned({w0, w1}));
wire [4:0] t20; assign t20 = {<<37{a2}};
assign o6 = (((1'b1 + w1) * (w1 <<< a3)) ^ {4{a5}});
endmodule
