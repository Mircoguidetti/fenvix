// cs18
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = s[0] ? sa : b;
 assign h = s[0] ? {8'b0, a} : {8'b0, b};
endmodule
