module t(input clk, input [7:0] d, output logic [7:0] q); wire a = 0; wire b = ~a; logic e; initial begin assert (b) e = 1; else e = 0; end always_ff @(posedge clk) if (e) q <= d; endmodule
