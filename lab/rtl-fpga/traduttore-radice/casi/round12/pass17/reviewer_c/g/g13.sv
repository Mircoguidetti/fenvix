module t(input clk, input [3:0] d, output logic [3:0] o); always @(posedge clk) begin : b reg [3:0] t; t = t + d; o <= t; end endmodule
