module t(input clk, input d, output logic q, r); logic a = 1; logic b = a; initial q = b; always @(posedge clk) begin q <= d; r <= b; end endmodule
