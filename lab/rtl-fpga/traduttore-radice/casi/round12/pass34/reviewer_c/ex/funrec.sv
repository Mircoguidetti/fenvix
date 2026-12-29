module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
function automatic [7:0] fa(input [3:0] n); fa = n < 2 ? 1 : n * fa(n-1); endfunction always @(posedge clk) q <= fa(4); assign w=fa(5);
endmodule
