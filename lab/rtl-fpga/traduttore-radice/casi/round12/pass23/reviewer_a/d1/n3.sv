//# n3
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic void g(input int n, output [7:0] r); r = 0; for (int i = 0; i < n; i++) r[i] = i[0]; endfunction
function automatic [7:0] f(input int n); g(n, f); f = f + 1; endfunction
localparam P = f(10); assign o = P ^ d; endmodule
