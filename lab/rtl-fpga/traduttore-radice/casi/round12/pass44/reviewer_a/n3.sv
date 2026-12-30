module n3(input clk, input [3:0] p, input [63:0] d, output logic [1023:0] b); logic [1023:0] n; always_comb begin n=b; n[{p,6'd0} +: 8] = d[7:0]; end always_ff @(posedge clk) b<=n; endmodule
