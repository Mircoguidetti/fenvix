module dropped_lat7(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v1 = 1;
always_latch if (en) v1 = 0;
logic [7:0] q; always_ff @(posedge clk) q <= a;
logic [7:0] r; always_ff @(posedge v1) r <= r + 1;
assign o = q ^ r;
endmodule
