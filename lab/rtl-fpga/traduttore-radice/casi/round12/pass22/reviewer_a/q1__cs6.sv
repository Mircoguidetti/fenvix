// cs6
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = signed'(a[3:0]) + 16'sd0;
 assign h = {{12{a[3]}}, a[3:0]};
endmodule
