// sh3
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = (sa >>> b[2:0]) + 8'd0;
 assign h = {8'b0, a} >> b[2:0];
endmodule
