
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [15:0] f(input [7:0] x); f[15:8] = x; f[7:0] = f[15:8] + 1; endfunction assign o = f(a); assign e = {a, 8'(a + 1)};
endmodule
