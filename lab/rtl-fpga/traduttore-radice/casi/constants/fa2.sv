module fa2(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function automatic [7:0] f(input signed [2:0] k, input [7:0] v); f = v[k]; endfunction always @(posedge clk) q <= f(i, d);
endmodule
