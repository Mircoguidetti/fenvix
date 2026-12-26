//# i8
module t(input clk, input [7:0] a, output logic [15:0] o);
logic [15:0] m [0:15]; genvar g; generate for (g=0; g<16; g++) begin: x initial m[g] = 16'(g*g + 3); end endgenerate
always_ff @(posedge clk) begin if (a[7]) m[a[3:0]] <= {8'h0,a}; o <= m[a[6:3]]; end endmodule
