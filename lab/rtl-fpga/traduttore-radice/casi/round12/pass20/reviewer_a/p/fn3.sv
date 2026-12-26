
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic int f(input int x, y = 5); return x * y; endfunction assign o = f(a) + f(.y(b), .x(3)); assign e = a * 5 + b * 3;
endmodule
