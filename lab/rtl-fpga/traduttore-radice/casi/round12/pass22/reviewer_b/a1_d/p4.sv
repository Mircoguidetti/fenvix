module t(input clk, input [7:0] a, input [3:0] i, output y,e, output [3:0] y1,e1);
logic [0:7] v; assign v=a; assign y=v[i[2:0]]; assign e=a[7-i[2:0]];
assign y1=v[i[1:0]+:4]; wire [7:0] z=a<<i[1:0]; assign e1=z[7:4];
endmodule
