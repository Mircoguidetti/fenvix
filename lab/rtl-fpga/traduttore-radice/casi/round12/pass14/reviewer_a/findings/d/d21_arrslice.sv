module t(input clk, input [7:0] a, output logic [7:0] o[4]); always_ff @(posedge clk) begin o[1:3] <= o[0:2]; o[0] <= a; end endmodule
