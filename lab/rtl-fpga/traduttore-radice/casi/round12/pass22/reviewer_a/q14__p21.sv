// p21
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = (s[3:0] % 3) * 2 % 3;
 assign h = 8'((32'(s[3:0]) % 3) * 2 % 3);
endmodule
