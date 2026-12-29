module t(input clk, input [3:0] n, input [7:0] d, output logic [7:0] y); logic [7:0] m[1:16]; wire [3:0] k = n + 1; always @(posedge clk) begin m[k] <= d; y <= m[{1'b0,k}]; end endmodule
