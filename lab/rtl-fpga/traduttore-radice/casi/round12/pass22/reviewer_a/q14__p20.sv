// p20
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a & b == 8'h1;
 assign h = b == 1 ? {7'b0, a[0]} : 0;
endmodule
