module a1(input clk, input [69:0] a, b, output logic [79:0] y);
function signed [69:0] g(input [69:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; for (k = 0; k < 70; k = k + 1) begin g[k] = x[k] ^ c; c = c & x[k]; end end endfunction
assign y = g(b, 3) | {10'b0,a};
endmodule
module a2(input clk, input [69:0] a, b, input [3:0] p, output logic [79:0] y);
function signed [69:0] g(input [69:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; for (k = 0; k < 70; k = k + 1) begin g[k] = x[k] ^ c; c = c & x[k]; end end endfunction
assign y = g(b, p) | {10'b0,a};
endmodule
