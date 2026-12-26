// nb3 overlapped
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) begin g <= a; g[3:0] <= ~a[3:0]; g[a[1:0]] <= 1; end always_ff @(posedge clk) begin h <= {a[7:4], ~a[3:0] | 4'(1 << a[1:0])}; end endmodule
