
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function signed [3:0] f(input signed [7:0] x); return x >>> 4; endfunction assign o = f(a); assign e = {{28{a[7]}}, a[7:4]};
endmodule
