//# f6
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic integer f(input integer n); if (n <= 1) f = 1; else f = f(n-1) + f(n-2) * 2; endfunction
localparam P = f(11); assign o = P ^ d; endmodule
