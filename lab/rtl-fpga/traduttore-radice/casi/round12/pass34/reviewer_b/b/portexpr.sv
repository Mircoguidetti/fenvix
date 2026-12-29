module sub(.p({x,y}), .q(z[3:1]), clk); input [3:0] x; input [1:0] y; output [3:1] z; input clk; reg [4:0] z_; wire [4:0] zz = z_; assign z = zz[3:1]; always @(posedge clk) z_ <= x + y; endmodule
module leaf(a,b,y); input [7:0] a; input signed [3:0] b; output [7:0] y; assign y = a + b; endmodule
module t(input clk, input [5:0] i, input signed [3:0] s, input [3:0] u, output [2:0] o, output [7:0] y1,y2,y3, output c);
 sub u0(.p(i), .q(o), .clk(clk)); leaf l1(s, u, y1); leaf l2(.a({s,u}), .b(s[2:0]), .y(y2)); wire [3:0] lo; leaf l3(i, -1, {c,y3[7:5],lo}); assign y3[4:0] = {1'b0,lo};
endmodule
