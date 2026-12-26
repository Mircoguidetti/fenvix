//# u12
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input int n); f = 0; for (int i = 0; i < 40; i++) begin case (i) 0, 1, 2: f[i] = 1; 35: f[i] = 1; default: ; endcase end endfunction
localparam P = f(34); assign o = P ^ d; endmodule
