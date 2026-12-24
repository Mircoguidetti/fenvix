module div_index_comb(input [7:0] x, input [7:0] a, output [7:0] y);
 wire [7:0] t [0:3]; assign t[0]=a; assign t[1]=~a; assign t[2]=a+1; assign t[3]=a-1;
 assign y = t[x / 10];
endmodule
