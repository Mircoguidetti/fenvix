
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [7:0] f(input [7:0] v, w); for (int i = 0; i < 4; i++) begin logic [7:0] t = 0; t = t + v; f = t; end endfunction assign o = f(a, b); assign e = a;
endmodule
