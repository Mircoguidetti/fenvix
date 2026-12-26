module t(input clk, input [31:0] a, input [2:0] s, output [39:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
logic [3:0][7:0] v; assign v=a; wire signed [3:0][7:0] w=a;
assign y=40'(v); assign e=a; assign y1=40'(v+32'd1); assign e1={8'd0,a}+1; assign y2=40'(w); assign e2={{8{a[31]}},a}; assign y3=40'(~v); assign e3=~{8'd0,a};
assign y4={4'(v),4'(w)}; assign e4={a[3:0],a[3:0]};
endmodule
