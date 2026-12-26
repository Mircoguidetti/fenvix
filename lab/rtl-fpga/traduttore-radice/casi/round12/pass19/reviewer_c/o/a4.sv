module t(input clk, input [31:0] a, input [4:0] s, output reg [31:0] q, output reg [5:0] c);
function automatic [5:0] clz(input [31:0] x); for (int i = 31; i >= 0; i--) if (x[i]) return 31 - i; return 32; endfunction
always_ff @(posedge clk) begin c <= clz(a); q <= (a << s) | (a >> (32 - s)); end
endmodule
