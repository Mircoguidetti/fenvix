module x6(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
function automatic logic [7:0] f(input logic [7:0] x, input int n); if (n == 0) return x; return f({x[6:0], x[7]}, n - 1); endfunction
always_ff @(posedge clk) q <= f(a, 3); assign r = f(b, a[1:0]); assign s = f(q, 8);
endmodule
