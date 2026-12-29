module t(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m[1:4]; always_ff @(posedge clk) begin m[1] <= d; for (int i=2;i<=4;i++) m[i] <= m[i-1]; end assign y = m[4]; endmodule
