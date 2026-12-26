module s14(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [1:0] div; always_ff @(posedge clk) div <= div + 1;
logic s; always_ff @(posedge en) s <= div[1];
always_ff @(posedge div[1] or posedge s) if (s) q <= 8'h11; else q <= q + a;
always_ff @(negedge div[0] iff s) r <= r + q;
endmodule
