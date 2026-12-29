//C clk=2
module case_484550907(input clk, input [99:0] a0, input [127:0] a1, input [31:0] a2, input [12:0] a3, output logic [268:0] o);
wire [99:0] t0; assign t0 = {<<100{a0}};
wire [89:0] o0_; assign o0_ = (t0 > (2 ** a2));
wire [31:0] t2; assign t2 = {<<16{a2}};
wire [15:0] o1_; assign o1_ = ($signed(a3) ** $signed(a1)) | t2;
wire [112:0] t4; assign t4 = {<<8{a3, a0}};
wire [32:0] o2_; assign o2_ = 8'((a0 ** a3)) | t4;
wire [64:0] o3_; assign o3_ = ((2 ** a1) > (a2 ** 100'd5));
wire [159:0] t7; assign t7 = {>>3{a2, a1}};
wire [64:0] o4_; assign o4_ = 8'((a2 ** 128'd5)) ^ t7;
always_ff @(posedge clk) o <= {o0_, o1_, o2_, o3_, o4_};
endmodule
