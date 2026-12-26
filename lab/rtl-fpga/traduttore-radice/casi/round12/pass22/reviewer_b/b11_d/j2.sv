module sub(input [7:0] a, output o); typedef logic [3:0] b_t; assign o=^a[2:0]; endmodule
module t(input clk, input [7:0] a, output y, z); typedef logic [5:0] b_t; localparam X=b_t'(8'd200)+1; if (b_t'(X)>3) assign y=1; else assign y=0; sub s(a,z); endmodule
