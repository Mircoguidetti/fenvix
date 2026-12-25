module t(input clk, input [2:0] in, output logic [7:0] n); logic z = 1; logic [7:0] k = 0; always @(z) k += 1; always @(posedge clk) begin if (in[0]) z <= ~z; n <= k; end endmodule
