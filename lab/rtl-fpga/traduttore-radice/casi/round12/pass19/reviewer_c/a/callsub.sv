module t(input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
reg [7:0] c;
function automatic [7:0] f(input [7:0] x); c = c + 1; f = x; endfunction
always_comb begin c = b; q = 8'(f(a) ** 0); n = c; end
endmodule
