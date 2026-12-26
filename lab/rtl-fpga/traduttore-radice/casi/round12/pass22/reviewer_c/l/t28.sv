module t28(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) begin automatic logic [7:0] t = a; t = t + y; y <= t; end endmodule
