//C clk=2
module case_1633000003(input clk, input [63:0] a0, input [47:0] a1, input [16:0] a2, input [99:0] a3, output logic [195:0] o);
wire [95:0] t0; assign t0 = {<<35{a1, a1}};
wire [111:0] t1; assign t1 = {>>64{a0, a1}};
wire [39:0] o0_; assign o0_ = ~t0;
wire [16:0] t3; assign t3 = {<<35{a2}};
wire [32:0] o1_; assign o1_ = ^t3;
wire [63:0] t5; assign t5 = {<<64{a0}};
wire [32:0] o2_; assign o2_ = ($signed(a2) ** 3);
wire [89:0] o3_; assign o3_ = (2 ** a1) >> (a1 ** 3);
always_ff @(posedge clk) o <= {o0_, o1_, o2_, o3_};
endmodule
