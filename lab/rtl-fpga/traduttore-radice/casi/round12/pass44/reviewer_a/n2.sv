module n2(input clk, input [3:0] p, input [63:0] d, output logic [1023:0] b); logic [1023:0] n; always_comb begin n=b; n[(p^4'd1)*64+32 +: 32] = d[31:0]; end always_ff @(posedge clk) b<=n; endmodule
