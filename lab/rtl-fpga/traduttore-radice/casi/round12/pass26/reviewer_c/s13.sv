module s13(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
wire m = a[0] ? clk : en;
always_ff @(posedge m) q <= q + a;
always_ff @(posedge clk or negedge en) if (!en) r <= 0; else r <= r + 1;
endmodule
