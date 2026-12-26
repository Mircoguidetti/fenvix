// c5
module t(input clk, input [7:0] a, b, input [31:0] s, output [1:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 logic [1:0] r; always_comb case (sa) -1: r = 1; 8'h80: r = 2; default: r = 3; endcase
 assign g = r;
 assign h = a == 128 ? 2'd2 : 2'd3;
endmodule
