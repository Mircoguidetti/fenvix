module t(input clk, input [3:0] a, output logic [3:0] y); always_ff @(posedge clk) begin : b static logic [3:0] k = 3; k = k + a; y <= k; end endmodule
