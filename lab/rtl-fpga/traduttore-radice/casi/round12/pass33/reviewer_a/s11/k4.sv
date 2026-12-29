module t(input clk, input [3:0] a[2], input logic s, output logic [3:0] y[3]); always_ff @(posedge clk) begin y[0] <= a[s]; y[1:2] <= a; end endmodule
