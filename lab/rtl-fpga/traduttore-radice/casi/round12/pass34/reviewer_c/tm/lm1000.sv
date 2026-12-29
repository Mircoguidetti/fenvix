module t(input clk, input [999:0] d, input [9:0] s, output [999:0] q);
reg [999:0] r; reg [999:0] e; always @(posedge clk) r = d; always @(posedge clk) e <= d ^ e;
for (genvar i=0;i<1000;i++) begin : g reg l; always @* if (e[i]) l = r[i] ^ r[(999-i)] ^ r[s]; assign q[i] = l; end
endmodule
