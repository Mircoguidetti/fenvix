module t(input clk, input [7:0] a, output logic [7:0] y);
 wire [7:0] v [3]; assign v[0]=a, v[1]=~a, v[2]=a+1; assign y = v.sum() with (item & 8'h3);
endmodule
