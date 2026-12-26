
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [31:0] f(input [7:0] x, input signed [7:0] y); f = 0; f += x + y; endfunction assign o = f(a, s); assign e = {24'b0, a} + {24'b0, s};
endmodule
