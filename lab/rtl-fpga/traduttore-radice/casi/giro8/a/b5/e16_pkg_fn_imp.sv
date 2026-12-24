package p; function automatic logic signed [4:0] inc(logic signed [4:0] x); return x + 1; endfunction endpackage
module e16_pkg_fn_imp import p::*; (input clk, input signed [4:0] a, output reg [7:0] q); always_ff @(posedge clk) q <= inc(a) + 8'sd2;
endmodule
