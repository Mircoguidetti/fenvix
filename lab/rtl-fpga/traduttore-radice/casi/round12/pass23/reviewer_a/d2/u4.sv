//# u4
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input int n); f = 0; for (int i = n; i > 0; i--) f[i -: 4] = 4'(i); endfunction
localparam P = f(6); assign o = P ^ d; endmodule
