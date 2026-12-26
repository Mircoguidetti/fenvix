module s11(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic d; always_ff @(posedge en) d <= ~d;
always_ff @(posedge clk iff d) q <= q + a;
always_ff @(posedge d iff clk) r <= r + a;
endmodule
