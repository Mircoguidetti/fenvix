module t(input clk, input [3:0] n, input [7:0] d, output logic [7:0] y); logic [7:0] m[1:16]; always @(posedge clk) begin m[n+1] <= d; y <= m[n + 5'd1]; end endmodule
