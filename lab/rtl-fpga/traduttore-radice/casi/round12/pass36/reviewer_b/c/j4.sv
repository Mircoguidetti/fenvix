module j4(input [7:0] d, output [31:0] y, output [31:0] z);
function automatic logic [31:0] f(logic [7:0] s); f = 0; foreach (s[i]) f = {f[27:0], 4'(i)}; endfunction
function automatic logic [31:0] g(logic [7:0] s); g = 0; for (int i=$left(s); i>=$right(s); i--) g = {g[27:0], 4'(i)}; endfunction
assign y = f(d); assign z = g(d); endmodule
