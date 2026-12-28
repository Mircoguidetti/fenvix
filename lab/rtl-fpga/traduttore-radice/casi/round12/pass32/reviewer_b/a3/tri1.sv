module tri1_(input clk, input [3:0] a,b, input oa,ob, output [3:0] y, output z); wire [3:0] t; assign t=oa?a:4'bz; assign t=ob?b:4'bz; assign y=t; bufif1(z,a[0],oa); endmodule
module tri1(input clk, input [3:0] a,b, input oa, output [3:0] y, output z); tri1_ u(.clk,.a,.b,.oa,.ob(~oa),.y,.z); endmodule
