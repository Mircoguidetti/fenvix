
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic int f(input int n); if (n <= 1) return 1; return n * f(n - 1); endfunction assign o = f(a[2:0]); logic [31:0] z; always_comb begin z = 1; for (int i = 2; i <= a[2:0]; i++) z *= i; end assign e = z;
endmodule
