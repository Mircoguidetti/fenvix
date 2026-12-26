//# f3
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic int f(input int n); int a [4]; int s; s = 0; foreach (a[i]) a[i] = i * n; foreach (a[i]) s += a[i] - (i % 2 ? 7 : -3); do s--; while (s % 5 != 0); while (1) begin s++; if (s % 7 == 0) break; end return s; endfunction
localparam P = f(13); assign o = P ^ d; endmodule
