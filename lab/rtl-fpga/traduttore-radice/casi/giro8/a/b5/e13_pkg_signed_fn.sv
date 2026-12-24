module e13_pkg_signed_fn(input clk, input signed [4:0] a, output reg [7:0] q); function automatic signed [4:0] inc(input signed [4:0] x); return x + 1; endfunction always_ff @(posedge clk) q <= inc(a) + 8'sd1;
endmodule
