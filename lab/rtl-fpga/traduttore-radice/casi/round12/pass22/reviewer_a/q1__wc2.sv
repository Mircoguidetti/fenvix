// wc2
module t(input clk, input [7:0] a, b, input [31:0] s, output [0:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a !=? 8'b1x0z_1??0;
 assign h = !(a[7] & !a[5] & a[3] & !a[0]);
endmodule
