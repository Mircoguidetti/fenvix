module t(input clk, input [31:0] a, input [2:0] s, output [15:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
logic [3:0][7:0] v; assign v=a; 
assign y=16'(v); assign e=a[15:0]; assign y1=16'(v+1); assign e1=a[15:0]+1; assign y2=16'(v*v); assign e2=a[15:0]*a[15:0]; assign y3=16'(-v); assign e3=-a[15:0];
assign y4=16'(v==32'd5 ? 1 : v>32'h7fffffff); assign e4=a==5?1:a[31];
endmodule
