
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic logic [15:0] f(input signed [15:0] x); return x; endfunction assign o = f(s); assign e = {16'b0, {8{s[7]}}, s};
endmodule
