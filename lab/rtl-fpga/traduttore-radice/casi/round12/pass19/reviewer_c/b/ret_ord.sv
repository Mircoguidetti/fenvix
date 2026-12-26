module t(input clk, input [7:0] a, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] nxt(input [7:0] x); n = n + x; return n; endfunction
function automatic [7:0] g(input [7:0] x); return n + nxt(x); endfunction
always_ff @(posedge clk) q = g(a);
endmodule
