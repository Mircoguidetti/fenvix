module rf_concat_swap(input clk, input [7:0] a, input c, output logic [7:0] q, r); always_ff @(posedge clk) begin if (c) {q, r} = {a, q}; else {q[3:0], r} = {r, q[7:4]}; end endmodule
