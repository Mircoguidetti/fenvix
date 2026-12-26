module dropped_lat4(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v1 = 0;
always_latch if (en) v1 = 1;
logic [7:0] q; always_ff @(posedge clk) q <= a;
always_ff @(negedge v1) o <= q;
endmodule
