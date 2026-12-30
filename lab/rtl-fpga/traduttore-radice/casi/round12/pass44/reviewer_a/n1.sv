module n1(input clk, input [3:0] p, input [63:0] d, output logic [1023:0] b); logic [1023:0] n; always_comb begin n=b; n[p*64 +: 64] = d; end always_ff @(posedge clk) b<=n; endmodule
