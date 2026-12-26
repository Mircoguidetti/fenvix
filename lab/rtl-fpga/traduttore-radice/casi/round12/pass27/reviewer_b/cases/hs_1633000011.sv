//C clk=2
module case_1633000011(input clk, input [62:0] a0, input [62:0] a1, input [47:0] a2, input [7:0] a3, output logic [215:0] o);
wire [62:0] t0; assign t0 = {<<3{a1}};
wire [7:0] o0_; assign o0_ = (t0 > (a1 ** 2));
wire [39:0] o1_; assign o1_ = (a2 ** 2);
wire [47:0] t3; assign t3 = {<<64{a2}};
wire [31:0] o2_; assign o2_ = t3 | (a2 ** a2);
wire [62:0] t5; assign t5 = {<<96{a1}};
wire [7:0] o3_; assign o3_ = ^t5;
wire [47:0] t7; assign t7 = {<<1{a2}};
wire [127:0] o4_; assign o4_ = t7;
always_ff @(posedge clk) o <= {o0_, o1_, o2_, o3_, o4_};
endmodule
