module t(input clk, input [249:0] d, input [9:0] s, output [249:0] q);
reg [249:0] r; reg [249:0] e; always @(posedge clk) r = d; always @(posedge clk) e <= d ^ e;
for (genvar i=0;i<250;i++) begin : g reg l; always @* if (e[i]) l = r[i] ^ r[(249-i)] ^ r[s]; assign q[i] = l; end
endmodule
