
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [7:0] f(input [7:0] x); f = 9; unique if (x[0]) return 1; else if (x[1]) return 2; endfunction assign o = f(a); assign e = a[0] ? 1 : a[1] ? 2 : 9;
endmodule
