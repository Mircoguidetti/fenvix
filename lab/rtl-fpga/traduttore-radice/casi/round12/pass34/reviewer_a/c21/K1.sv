module t(input clk, we, input [0:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:0]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
