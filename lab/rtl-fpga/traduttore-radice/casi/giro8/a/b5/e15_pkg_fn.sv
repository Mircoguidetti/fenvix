package p; function automatic logic signed [4:0] inc(logic signed [4:0] x); return x + 1; endfunction endpackage
module e15_pkg_fn(input clk, input signed [4:0] a, output reg [7:0] q); always_ff @(posedge clk) q <= p::inc(a);
endmodule
