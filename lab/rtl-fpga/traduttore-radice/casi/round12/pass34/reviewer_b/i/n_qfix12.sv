module t(input logic clk, input logic [11:-8] a, input logic signed [3:0] k, output logic g, output logic [3:0] h); always_ff @(posedge clk) begin g <= a[k]; h <= a[k +: 4]; end endmodule
