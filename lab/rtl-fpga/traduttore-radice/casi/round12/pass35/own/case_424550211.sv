//C clk=2
module case_424550211(input clk, input [62:0] a0, input [32:0] a1, input [15:0] a2, input [95:0] a3, output logic [200:0] o);
wire [15:0] t0; assign t0 = {<<16{a2}};
wire [32:0] t1; assign t1 = {<<33{a1}};
wire [127:0] o0_; assign o0_ = ~t0;
wire [62:0] t3; assign t3 = {<<1{a0}};
wire [158:0] t4; assign t4 = {>>33{a3, a0}};
wire [64:0] o1_; assign o1_ = t3 >> t4;
wire [31:0] t6; assign t6 = {>>16{a2, a2}};
wire [7:0] o2_; assign o2_ = (t6 > (a2 ** 96'd5));
always_ff @(posedge clk) o <= {o0_, o1_, o2_};
endmodule
