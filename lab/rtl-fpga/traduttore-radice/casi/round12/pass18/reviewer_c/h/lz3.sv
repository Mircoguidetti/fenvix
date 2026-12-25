module t(input clk, input [7:0] a, output logic [15:0] o); always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) o[i*5 +: 5] <= 5'(20 / i + 3); end endmodule
