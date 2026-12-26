
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [31:0] f(input signed [3:0] x, y, input z); return x + y - z; endfunction assign o = f(a, b, c); assign e = 32'(a[3:0]) + 32'(b[3:0]) - c;
endmodule
