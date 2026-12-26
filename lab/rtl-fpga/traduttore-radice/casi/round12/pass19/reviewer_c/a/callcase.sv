module t(input clk, input [7:0] a, input [7:0] b, output reg [3:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
always_ff @(posedge clk) begin q <= b[3:0] | {4{|(f(a) | 8'h1)}}; end
endmodule
