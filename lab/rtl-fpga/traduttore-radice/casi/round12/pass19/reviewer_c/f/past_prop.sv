module t(input clk, input [1:0] a, output [1:0] q);
genvar i; generate for (i=0;i<2;i++) begin : g wire x = a[i]; assign q[i] = $past(x, 1, 1'b1, @(posedge clk)); end endgenerate
endmodule
