module t_7(input clk, input [7:0] a, output logic [7:0] o, p); logic [7:0] m [8]; always @(posedge clk) begin m[a[2:0]] = a; p <= m[a[5:3]]; m[a[5:3]][a[2:0]] = 1; end assign o = m[a[2:0]]; endmodule
