module n5(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 function automatic logic [7:0] f(int n, logic [7:0] x); if (n == 0) return x; return f(n - 1, {x[6:0], x[7] ^ x[3]}); endfunction always_ff @(posedge clk) q <= f(3, a); assign o = f(5, b);
endmodule
