//C clk=2
module c103(input clk, input signed [47:0] a0, input signed [32:0] a1, input [16:0] a2, input [127:0] a3, input signed [0:0] a4, input [4:0] a5, output logic [47:0] o0, output logic [4:0] o1, output logic [16:0] o2, output logic [99:0] o3, output logic [7:0] o4, output logic signed [95:0] o5, output logic [7:0] o6);
wire signed [127:0] w0 = a4 * a2;
wire [32:0] w1 = a0 * a4;
wire signed [95:0] w2 = w1 ^ a4;
assign o0 = (&a0 ? $unsigned((w0 >>> w1)) : ((a0 <<< a5) | (64'h8000000000000000 + a4)));
wire [4:0] t4; assign t4 = {<<8{a5}};
wire [127:0] t5; assign t5 = {<<16{a3}};
assign o1 = {a1, a0};
wire [32:0] t7; assign t7 = {<<8{a1}};
assign o2 = &(((a5 == w0) + (w2 | 1)));
wire [32:0] t9; assign t9 = {<<4{a1}};
always_comb if (((&w2 ? a0 : 32'hffffffff) & (a5 & w1))) o3 = (31'(a2) & (3 & a0)); else o3 = ((33'h1ffffffff & a5) ^ (a4 | a3));
always_comb if ($unsigned((w2 <<< w1))) o4 = ((a5 ^ a1) <<< 62); else o4 = ($unsigned(8'sd5) >= (2 ** 3));
wire [32:0] t12; assign t12 = {<<16{w1}};
wire [16:0] t13; assign t13 = {<<42{a2}};
assign o5 = (((&w0 ? a1 : a4) - {a1, a3}) * ((a3 ^ a3) | (2 ** a4)));
wire [127:0] t15; assign t15 = {<<{w0}};
always_comb case ((0 >> a5)) 64'd2: o6 = (^a3 ? (a0 > a0) : (w1 * a0)); a3: o6 = (a5 ^ 1); default: o6 = ((^a4 ? a3 : 2) ^ (a5 <<< 69)); endcase
endmodule
