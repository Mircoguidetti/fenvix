//# n1b
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [7:0] f(input int n, input int m); f = m; for (int i = 0; i < n; i++) f[i] = i < 8; endfunction
localparam P = f(10, 8); assign o = P ^ d; endmodule
