//# u1
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [7:0] f(input int n); logic [7:0] m [4]; f = 0; for (int i = 0; i < n; i++) m[i] = 8'(i*3+1); for (int i = 0; i < 4; i++) f += m[i]; endfunction
localparam P = f(6); assign o = P ^ d; endmodule
