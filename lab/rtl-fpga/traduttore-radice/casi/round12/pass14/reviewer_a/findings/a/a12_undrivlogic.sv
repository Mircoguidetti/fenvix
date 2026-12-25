module t(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] w; logic e; always_ff @(posedge clk) if (!e) q <= w + d; endmodule
