module s13b(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
wire m = a[0] ? clk : en;
always_ff @(posedge m) q <= q + 1;
endmodule
