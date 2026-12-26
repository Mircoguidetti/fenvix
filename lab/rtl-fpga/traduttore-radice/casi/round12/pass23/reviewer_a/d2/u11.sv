//# u11
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input int n); f = 1; repeat (n) f = {f[30:0], f[31] ^ f[21]}; f[n/2 +: 4] = 5; endfunction
localparam P = f(60); assign o = P ^ d; endmodule
