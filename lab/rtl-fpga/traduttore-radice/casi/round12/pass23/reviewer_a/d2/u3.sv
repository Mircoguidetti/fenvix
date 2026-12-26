//# u3
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input int n); f = 0; for (int i = 0; i < 4; i++) f[i*8+4 +: 8] = 8'(i*3+1); endfunction
localparam P = f(6); assign o = P ^ d; endmodule
