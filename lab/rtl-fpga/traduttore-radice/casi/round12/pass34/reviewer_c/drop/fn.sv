module t(input clk, input [7:0] d, input en, output reg [15:0] q);
function [1:0] f(input [15:0] x, input integer k); f = k==0 ? 2'b0 : x[k*2-1-:2]; endfunction for (genvar i=0;i<8;i++) always @(posedge clk) q[i*2+:2] <= f(q,i)^d[1:0];
endmodule
