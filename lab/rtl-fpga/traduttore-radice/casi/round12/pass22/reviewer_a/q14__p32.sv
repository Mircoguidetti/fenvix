// p32
module t(input clk, input [7:0] a, b, input [31:0] s, output [7:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = {2{a[3:0]}} ^ {a, b}[11:4];
 assign h = {2{a[3:0]}} ^ {a[3:0], b[7:4]};
endmodule
