module t(input clk, input [255:0] a, b, m, output logic [511:0] y, output logic e, l); always_ff @(posedge clk) begin y <= 512'(a) * b; e <= y == 512'd1234567; l <= y[511:256] < m; end endmodule
