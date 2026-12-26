
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic int f(logic signed [3:0] x, y); return x + y; endfunction assign o = f(a, b); assign e = {{28{a[3]}}, a[3:0]} + {{28{b[3]}}, b[3:0]};
endmodule
