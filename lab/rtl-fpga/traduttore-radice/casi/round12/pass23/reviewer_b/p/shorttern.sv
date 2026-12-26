module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin automatic int n=0; y=a[0]?n++:(n+=5); y[31:16]=n; end always_comb begin r=a[0]?0:5; r[31:16]=a[0]?1:5; end

endmodule
