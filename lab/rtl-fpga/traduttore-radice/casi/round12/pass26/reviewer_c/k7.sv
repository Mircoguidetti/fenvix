module k7(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
wire e = en; wire [1:0] g = {2{e}} & a[1:0];
always @(posedge clk iff g[1]) q <= q + a; always @(posedge clk iff ^g) r <= r + a;
endmodule
