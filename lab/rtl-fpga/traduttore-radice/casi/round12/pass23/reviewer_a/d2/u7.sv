//# u7
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input int n); int i; f = 0; i = 0; while (i < n) begin {f[i], f[i+1]} = 2'b01 + i; i += 3; end endfunction
localparam P = f(33); assign o = P ^ d; endmodule
