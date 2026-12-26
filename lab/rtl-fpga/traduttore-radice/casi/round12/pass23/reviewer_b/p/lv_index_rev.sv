module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] v; logic [2:0] k; logic [7:0] v2; logic [2:0] k2;
always_comb begin v=a; k=i; {v[k], k} = b[3:0]; y={k,v}; end
always_comb begin v2=a; k2=i; v2[k2]=b[3]; k2=b[2:0]; r={k2,v2}; end

endmodule
