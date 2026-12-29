module t(input clk, input [3:0] a, output logic [3:0] y); always @(posedge clk) begin @(posedge clk) y <= a; end endmodule
