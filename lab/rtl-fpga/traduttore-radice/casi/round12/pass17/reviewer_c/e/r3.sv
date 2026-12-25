module t(input signed [7:0] d, output logic y); always_comb begin y = 0; if (d inside {8'h33, [8'h10:8'hff]}) y = 1; end endmodule
