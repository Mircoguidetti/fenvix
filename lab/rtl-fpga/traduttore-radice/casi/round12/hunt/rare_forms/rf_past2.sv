module rf_past2(input clk, input [3:0] a, input e, output logic [3:0] q, r); always_ff @(posedge clk) begin q <= $past(a, 3); r <= e ? $past(a, 2) : $past(q); end endmodule
