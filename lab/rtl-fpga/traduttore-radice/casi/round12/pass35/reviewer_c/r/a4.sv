module t(input clk, input [3:0] a, output logic [3:0] y, z); always @(posedge clk) begin y = a; z = y; y <= #0 z + 1; end endmodule
