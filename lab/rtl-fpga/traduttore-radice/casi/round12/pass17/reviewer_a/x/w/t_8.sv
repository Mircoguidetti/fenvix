module t_8(input clk, input [7:0] a, output logic [7:0] o); logic [2:0] i; logic [7:0] m [8]; always @(posedge clk) begin i = a[2:0]; m[i] <= a; i = i + 1; m[i] <= ~a; o <= m[i]; end endmodule
