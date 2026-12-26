module t29(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) begin int c = 0; c = c + 1; y <= c; end endmodule
