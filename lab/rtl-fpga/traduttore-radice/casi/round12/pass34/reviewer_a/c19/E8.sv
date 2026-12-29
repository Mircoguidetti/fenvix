module t(input clk, input signed [2:0] n, input [7:0] d, output logic [7:0] q); logic [7:0] m [-8:7]; always_ff @(posedge clk) begin m[n] <= d; q <= m[n]; end endmodule
