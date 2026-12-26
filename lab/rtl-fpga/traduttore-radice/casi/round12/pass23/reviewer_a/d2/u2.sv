//# u2
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input int n); f = 0; for (int i = 0; i < n; i++) f[i*8 +: 8] = 8'(i*3+1); endfunction
localparam P = f(6); assign o = P ^ d; endmodule
