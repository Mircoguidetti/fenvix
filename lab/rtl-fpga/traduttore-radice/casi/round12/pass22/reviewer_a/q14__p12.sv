// p12
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a << 1 << 1;
 assign h = {a[5:0], 2'b0};
endmodule
