module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[-2:2]; logic signed [2:0] k; assign k=3'(i); always_comb begin foreach(m[z]) m[z]=a+z; y= (k>=-2&&k<=2)?m[k]:0; r=(k>=-2&&k<=2)?8'(a+k):0; end

endmodule
