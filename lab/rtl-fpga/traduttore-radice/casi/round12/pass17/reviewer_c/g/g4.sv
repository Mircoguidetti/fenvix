module t(input clk, input d, output logic q, r); wire c2 = clk; logic a; always @(posedge clk) a <= d; always @(posedge c2) q <= a; wire c3 = ~clk; always @(negedge c3) r <= a; endmodule
