module t_undr(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [0:5]; always_ff @(posedge clk) begin if (a[7]) m[a[2:0]] <= a; o <= m[a[5:3]]; end endmodule
