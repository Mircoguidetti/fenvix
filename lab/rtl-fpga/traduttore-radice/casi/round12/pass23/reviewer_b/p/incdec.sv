module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin int k; k=a; y=0; y[15:0]=k++; y[31:16]=++k; y[47:32]=k--; y[63:48]=--k; r={16'(a),16'(a+2),16'(a+2),16'(a)}; end

endmodule
