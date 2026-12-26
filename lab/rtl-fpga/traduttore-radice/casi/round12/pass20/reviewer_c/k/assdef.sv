module t_assdef(input clk, input a, input [7:0] d, output logic [7:0] n = 0); logic [7:0] q; always_ff @(posedge clk) begin q <= d; assert #0 (a) else n <= q; end endmodule
