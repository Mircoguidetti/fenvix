// sh6
module t(input clk, input [7:0] a, b, input [31:0] s, output [15:0] g, h);
 logic signed [7:0] sa, sb; assign sa = a, sb = b;
 logic signed [7:0] x; always_comb begin x = sa; x >>>= b[2:0]; end
 assign g = {8'b0, x};
 assign h = {8'b0, 8'({{8{a[7]}}, a} >> b[2:0])};
endmodule
