module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2], w [2]; always_ff @(posedge clk) begin w = n; n[0] = a; y <= w[0] + w[1]; end assign n[1] = b; endmodule
