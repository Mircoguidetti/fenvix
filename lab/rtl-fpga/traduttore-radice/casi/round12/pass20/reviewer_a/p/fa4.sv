
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function f(input [3:0] x); f = x; endfunction assign o = f(a); assign e = a[0];
endmodule
