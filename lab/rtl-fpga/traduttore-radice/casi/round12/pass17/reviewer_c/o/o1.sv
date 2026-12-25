module t(input clk, input [7:0] a, input [7:0] d, output logic [7:0] y); wire [2:0] i = a[2:0]; logic [7:0] m [8]; always_ff @(posedge clk) begin m[i] <= d; y <= m[i ^ 1]; end endmodule
