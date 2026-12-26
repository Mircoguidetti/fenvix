// cs19
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = s[0] ? sa : 0;
 assign h = s[0] ? {{8{a[7]}}, a} : 16'b0;
endmodule
