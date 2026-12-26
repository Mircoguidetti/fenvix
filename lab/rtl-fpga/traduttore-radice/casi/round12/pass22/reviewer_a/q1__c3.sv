// c3
module t(input clk, input [7:0] a, b, input [31:0] s, output [1:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 logic [1:0] r; always_comb case (sa[3:0]) -1: r = 1; 4'hf: r = 2; default: r = 3; endcase
 assign g = r;
 assign h = a[3:0] == 15 ? 2'd2 : 2'd3;
endmodule
