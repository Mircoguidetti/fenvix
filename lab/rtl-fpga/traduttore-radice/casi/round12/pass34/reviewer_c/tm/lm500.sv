module t(input clk, input [499:0] d, input [9:0] s, output [499:0] q);
reg [499:0] r; reg [499:0] e; always @(posedge clk) r = d; always @(posedge clk) e <= d ^ e;
for (genvar i=0;i<500;i++) begin : g reg l; always @* if (e[i]) l = r[i] ^ r[(499-i)] ^ r[s]; assign q[i] = l; end
endmodule
