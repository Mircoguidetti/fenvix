module t(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] m [4]; logic [1:0] k;
 task automatic f(input int n, ref logic [1:0] i, ref logic [7:0] x); if (n == 0) return; i = i + 2'd1; x = x + a; f(n-1, i, x); endtask
 always_ff @(posedge clk) begin k = a[1:0]; f(2, k, m[k]); y <= m[a[3:2]]; end
 assign z = m[k];
endmodule
