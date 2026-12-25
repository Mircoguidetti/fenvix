module t(input clk, input a, output logic [7:0] r); always_ff @(posedge clk iff a) r[7:4] <= r[7:4] + 4'd1; always_ff @(posedge clk) r[3:0] <= r[3:0] + 4'd1; endmodule
