module t(input [7:0] a, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] g(input [7:0] x); logic [7:0] i; i = x; return i + i++; endfunction
always_comb begin q = g(a); n = 0; end
endmodule
