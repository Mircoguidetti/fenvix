
module e2(input clk, c, input [7:0] a, input signed [3:0] b, output logic [15:0] r); always_ff @(posedge clk) begin if (c) r[7:0] <= $signed(a) ** b; r[15:8] <= b; end endmodule








