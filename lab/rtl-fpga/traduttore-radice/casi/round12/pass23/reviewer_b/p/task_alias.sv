module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
task automatic sw(inout logic [7:0] x, inout logic [7:0] z); logic [7:0] t; t=x; x=z; z=t; endtask
task automatic two(output logic [7:0] x, output logic [7:0] z, input logic [7:0] q); x=q; z=q+1; endtask
logic [7:0] m,n,p;
always_comb begin m=a;n=b; sw(m,n); two(p,p,a); y={m,n,p}; end
always_comb begin logic [7:0] q; q=a+1; r={b,a,q}; end

endmodule
