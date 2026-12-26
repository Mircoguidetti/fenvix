//C clk=2
module case_1633000000(input clk, input [7:0] a0, input [16:0] a1, input [63:0] a2, input [39:0] a3, output logic [112:0] o);
wire [63:0] t0; assign t0 = {<<65{a2}};
wire [7:0] t1; assign t1 = {<<8{a0}};
wire [7:0] o0_; assign o0_ = (t0 > t1);
wire [47:0] t3; assign t3 = {<<1{a0, a3}};
wire [16:0] t4; assign t4 = {<<7{a1}};
wire [32:0] o1_; assign o1_ = 33'(t3) >> t4;
wire [24:0] t6; assign t6 = {<<100{a1, a0}};
wire [31:0] o2_; assign o2_ = ((a0 ** 2) > t6);
wire [39:0] o3_; assign o3_ = ^(2 ** a3);
always_ff @(posedge clk) o <= {o0_, o1_, o2_, o3_};
endmodule
