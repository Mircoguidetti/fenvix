module case_414700316(input clk, f, e, input signed [4:0] i, j, input [7:0] d, output [23:0] o);
logic [23:0] v;
always_latch if (1) begin : p0 if (j inside {[0:13]}) v[j + 0] = d ^ i; end
always_latch if (e) begin : p1 if ((j >= 14) & (j < 18) & |d) v[j] = d ^ i; end
always_latch if (f) begin : p2 if (i >= 18 && i < 24) v[i] = ~d; end
assign o = v;
endmodule
