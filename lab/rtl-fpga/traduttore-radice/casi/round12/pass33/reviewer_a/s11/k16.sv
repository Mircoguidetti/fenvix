module t(input clk, input we, input [15:0] a, input [31:0] d, output logic [31:0] q); logic [31:0] m[65536]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
