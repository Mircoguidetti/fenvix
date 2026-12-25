module t(input clk, input [99:0] a, input [6:0] n, output logic [99:0] s, r, q); always_ff @(posedge clk) begin s <= a << n; r <= $signed(a) >>> n; q <= {a,a} >> n; end endmodule
