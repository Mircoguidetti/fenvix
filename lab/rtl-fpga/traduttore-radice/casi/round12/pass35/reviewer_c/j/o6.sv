module t(input clk, input signed [3:0] n, input [7:0] d, output logic [7:0] y); logic [7:0] m[-8:7]; always @(posedge clk) begin m[n] <= d; y <= m[n + 1]; end endmodule
