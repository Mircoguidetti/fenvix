//C clk=2
module c124(input clk, input signed [4:0] a0, input [30:0] a1, input signed [30:0] a2, input [14:0] a3, input [0:0] a4, input signed [0:0] a5, output logic [14:0] o0, output logic signed [62:0] o1, output logic [95:0] o2, output logic [7:0] o3, output logic [95:0] o4, output logic signed [69:0] o5, output logic [31:0] o6);
wire signed [30:0] w0 = a2 - a3;
wire signed [1:0] w1 = a1 >> a0;
wire signed [127:0] w2 = a0 + a5;
wire [30:0] t3; assign t3 = {<<8{w0}};
always_comb case ($unsigned(a4)) 1: o0 = ((a0 >> a5) == (a1 ** w1)); a5: o0 = {3{a2}}; default: o0 = ((0 + w0) ^ 48'(-8'sd3)); endcase
wire [30:0] t5; assign t5 = {<<31{a1}};
wire [30:0] t6; assign t6 = {<<2{a1}};
always_ff @(posedge clk) o1 <= (^a3 ? ((a1 >= w1) * (w1 & 40'd7)) : (^w1 ? (-8'sd3 ** 3) : (2 ** w1)));
wire [127:0] t8; assign t8 = {<<{w2}};
wire [30:0] t9; assign t9 = {<<16{a2}};
wire [0:0] t10; assign t10 = {<<15{a5}};
assign o2 = {a5, a3};
wire [0:0] t12; assign t12 = {<<40{a4}};
wire [30:0] t13; assign t13 = {<<8{a1}};
wire [0:0] t14; assign t14 = {<<15{a4}};
wire [0:0] t15; assign t15 = {<<2{a4}};
always_ff @(posedge clk) o3 <= ((w0[9:2] > (a4 | w0)) != (t12 | t13));
always_comb if (9'((a1 >> w0))) o4 = ((a2 >>> a4) < (1 ** 3)); else o4 = (2 ** w1);
wire [0:0] t18; assign t18 = {<<16{a5}};
always_comb if (8'((32'hffffffff * a2))) o5 = ({w2, a2} - (a2 * a3)); else o5 = -((w1 + 8'sd5));
wire [0:0] t20; assign t20 = {<<40{a4}};
always_comb case ((a5 + a0)) -1: o6 = (&a1 ? (a0 >> w1) : (^w2 ? a0 : a2)); a2: o6 = (|w0 ? a5 : a0); default: o6 = {1{a2}}; endcase
endmodule
