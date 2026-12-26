//# u5
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input logic signed [7:0] n); logic [7:-8] z; z = 0; f = 0; for (int i = n; i < 8; i++) z[i] = 1'(i>>1); return z; endfunction
localparam P = f(-9); assign o = P ^ d; endmodule
