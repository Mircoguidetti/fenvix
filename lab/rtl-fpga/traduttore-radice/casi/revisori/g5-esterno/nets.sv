module sub(input a, input [3:0] b, output y, output [3:0] z); assign y = a; assign z = b; endmodule
module q(input clk, input d, output [7:0] y, output [3:0] z);
 supply1 v; supply0 g; tri1 t1; tri0 t0; wire u;
 assign y[0]=v; assign y[1]=g; assign y[2]=t1; assign y[3]=t0; assign y[4]=u; assign y[7:6]=0;
 sub s(.y(y[5]), .z(z));
endmodule
