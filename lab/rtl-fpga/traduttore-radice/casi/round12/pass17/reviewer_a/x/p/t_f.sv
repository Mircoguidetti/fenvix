module t_f(input clk, input [7:0] a, output logic [7:0] o); logic [1:0][3:0] v; always_ff @(posedge clk) begin v[a[2:1]][a[5:3]] <= a[0]; end assign o = v; endmodule
