// in5
module t(input clk, input [7:0] a, b, input [31:0] s, output [0:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 ;
 assign g = a[3:0] inside {4'b1??0};
 assign h = a[3] & !a[0];
endmodule
