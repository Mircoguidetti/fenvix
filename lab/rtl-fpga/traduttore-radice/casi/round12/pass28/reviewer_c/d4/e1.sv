module e1(input clk, c, input signed [3:0] b, output logic [15:0] r); always_ff @(posedge clk) begin if (c) r[7:0] <= (-8'sd1) ** b; r[15:8] <= b; end endmodule









