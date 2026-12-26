module s4(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
wire g = en ? a[0] : a[1];
always @(posedge a[2] iff g) q <= q + 1;
always @(posedge clk) r <= q;
endmodule
