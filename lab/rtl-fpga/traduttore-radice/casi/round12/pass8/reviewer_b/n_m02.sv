module t(input clk, input [3:0] x,y, output [15:0] o);
 wor logic [3:0] a; assign a[0]=x[0]; assign a[0]=y[0]; assign a[1]=1'b0; assign a[3:2]=x[3:2];
 wand logic [3:0] b; assign b[0]=x[0]; assign b[0]=y[0]; assign b[1]=1'b0; assign b[3:2]=x[3:2];
 wor [7:0] c; assign c=x; assign c={y,4'h0}; assign o={a,b,c};
endmodule
