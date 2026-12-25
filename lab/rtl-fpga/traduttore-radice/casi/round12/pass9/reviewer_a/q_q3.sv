module t(input clk, input [2:0] a, input [7:0] d, output logic [7:0] o);
logic [7:0] m[8];
function automatic [7:0] f(input [7:0] x, input int k); if (k==0) return x; else return f(x^8'(k*3), k-1); endfunction
always @(posedge clk) begin m[a] <= f(d,3); o <= m[a+1]; end endmodule
