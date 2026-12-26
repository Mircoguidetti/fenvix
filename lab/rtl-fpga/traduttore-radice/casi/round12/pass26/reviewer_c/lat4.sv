module lat4(input clk, input en, input f, input [7:0] a, output logic [7:0] q, output logic [7:0] y);
logic l, m; always_latch if (en) l = f; always_latch if (clk) m = l;
always_ff @(posedge m) q <= q + a;
always_ff @(negedge en) y <= y + 1;
endmodule
