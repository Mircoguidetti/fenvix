// l13
module t(input clk, input [7:0] a, b, input [31:0] s, output [23:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = "abc" ^ a;
 assign h = 24'h616263 ^ a;
endmodule
