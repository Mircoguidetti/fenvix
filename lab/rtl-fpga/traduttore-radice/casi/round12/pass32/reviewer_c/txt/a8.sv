module t(input clk, input [1:0] n, k, input c, input [2:0] d, output logic [2:0] o); logic [2:0] f [2]; always_ff @(posedge clk) begin f[0] <= d; if (n < 3) f[1][n] <= c; end
assign o = f[0] ^ f[1];
endmodule
