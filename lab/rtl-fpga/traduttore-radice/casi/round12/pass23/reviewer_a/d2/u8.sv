//# u8
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic int w(input int n); return n * 2; endfunction
function automatic [31:0] f(input int n); f = 0; for (int i = 0; i < w(n); i++) f[i] = i < 32; endfunction
localparam P = f(17); assign o = P ^ d; endmodule
