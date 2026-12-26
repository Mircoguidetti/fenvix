
module q7(input clk, input [3:0] a, output logic [3:0] y); integer i; always_ff @(posedge clk) begin i = 0; while (i < 4) begin y[i] <= $sampled(i[0] ? a[i] : ~a[i]); i++; end end endmodule
