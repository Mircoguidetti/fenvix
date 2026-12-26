//C clk=2
module case_1633000015(input clk, input [15:0] a0, input [63:0] a1, input [30:0] a2, input [62:0] a3, output logic [331:0] o);
wire [30:0] t0; assign t0 = {<<63{a2}};
wire [63:0] t1; assign t1 = {<<33{a1}};
wire [39:0] o0_; assign o0_ = (t0 > t1);
wire [30:0] t3; assign t3 = {<<7{a2}};
wire [63:0] t4; assign t4 = {<<65{a1}};
wire [19:0] o1_; assign o1_ = {t3, t4};
wire [126:0] t6; assign t6 = {>>65{a1, a3}};
wire [15:0] o2_; assign o2_ = ((2 ** a2) > t6);
wire [63:0] t8; assign t8 = {<<63{a1}};
wire [127:0] o3_; assign o3_ = ^t8;
wire [31:0] t10; assign t10 = {>>16{a0, a0}};
wire [127:0] o4_; assign o4_ = ^t10;
always_ff @(posedge clk) o <= {o0_, o1_, o2_, o3_, o4_};
endmodule
