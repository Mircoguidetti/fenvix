//# f9
module t(input clk, input [7:0] d, output logic [127:0] o); 
function automatic logic [127:0] f(input int n); logic [3:0][31:0] m; for (int i=0;i<4;i++) begin m[i] = n*i; m[i][7:0] = ~m[i][7:0]; m[i][15 -: 4] = i; end return m; endfunction
localparam P = f(77777); assign o = P ^ d; endmodule
