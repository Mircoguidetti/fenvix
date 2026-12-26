// l1
module t(input clk, input [7:0] a, b, input [31:0] s, output [39:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = 40'd1099511627775 - a;
 assign h = {32'hffffffff, ~a};
endmodule
