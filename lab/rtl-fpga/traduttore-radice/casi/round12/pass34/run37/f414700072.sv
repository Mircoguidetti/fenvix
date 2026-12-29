module case_414700072(input clk, f, e, input [11:0] i, j, input [7:0] d, output [35:0] o);
logic [8:0][3:0] v;
always_latch if (f) begin : p0 automatic logic [11:0] n = j >> 1; if (n < 4) if (1) v[n + 0] = d ^ i; end
always_latch if (e) begin : p1 if (j < 9) if (j >= 4) v[j + 0][1:0] = d; end
assign o = v;
endmodule
