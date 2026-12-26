module k9(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
always @(posedge clk iff en or negedge a[0]) if (!a[0]) q <= 9; else q <= q + a;
always @(posedge f iff clk) r <= r + a;
endmodule
