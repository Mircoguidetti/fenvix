module t(input clk, input [7:0] d, output logic [7:0] q); wire en = 1; logic e2; always_ff @(posedge clk) e2 <= en; always_ff @(posedge clk) if (e2) q <= d; endmodule
