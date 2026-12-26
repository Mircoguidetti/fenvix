//# u10
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input int n); f = 0; for (int i = 0; i < 40; i++) begin if (i >= n) continue; f[i] = i < 32; end endfunction
localparam P = f(34); assign o = P ^ d; endmodule
