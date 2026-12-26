module t(input [7:0] a, input [7:0] b, output reg [3:0] q, output reg [7:0] n);
reg [7:0] c;
function automatic [7:0] f(input [7:0] x); c = c + 1; f = x; endfunction
always_comb begin c = b; q = 0; if ((f(a) & 8'h0f) > 8'h0f) q = 3; n = c; end
endmodule
