module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [128]; always @(posedge clk) begin for (int i = 1; i < 128; i++) m[i] <= m[i-1]; m[0] <= d; y <= m[127]; end endmodule
