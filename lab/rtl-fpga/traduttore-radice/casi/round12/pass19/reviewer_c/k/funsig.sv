module t(input signed [3:0] a, input [7:0] b, output [15:0] q);
function signed [3:0] f(input signed [3:0] x); f = x - 1; endfunction
assign q = b + f(a);
endmodule
