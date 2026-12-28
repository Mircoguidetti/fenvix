module t(input clk, input ck, input f, output [3:0] o);
function automatic logic w6f(input logic x); return x | !f & x; endfunction wire w6 = w6f(((clk + f + f) >> 1 != 0));
logic [3:0] q5; always @(w6) q5 = q5 + 1;
assign o = {q5}; endmodule
