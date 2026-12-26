module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] p,q,s; always_comb begin p=(q=(s=a+1)+1)+1; y={p,q,s}; end assign r={8'(a+3),8'(a+2),8'(a+1)};

endmodule
