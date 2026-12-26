module t5(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m[4]; always_ff @(posedge clk) begin m[a[1:0]] <= a; y <= m[a[3:2]]; end endmodule
