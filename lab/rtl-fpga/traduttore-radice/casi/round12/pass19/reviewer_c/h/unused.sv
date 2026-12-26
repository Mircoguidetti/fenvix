module t(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q, output reg [7:0] n);
function automatic [7:0] f(input [7:0] x); n = n + 1; f = x; endfunction
logic [7:0] z;
always_ff @(posedge clk) begin z = f(a); q <= b; end
endmodule
