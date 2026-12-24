module a29_const_func_call0(input clk, input [7:0] d, output reg [7:0] q);
function signed [3:0] f(input [7:0] x); f = x; endfunction
always @(posedge clk) q <= d + f(8'd13);
endmodule
