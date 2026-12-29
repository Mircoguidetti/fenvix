module t(input clk, input signed [2:0] i, input [2:0] r, input [7:0] d, output logic [7:0] y); logic [7:0] m[0:7]; always_ff @(posedge clk) begin if (i >= 0) m[i] <= d; y <= m[r]; end endmodule
