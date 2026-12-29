module case_414700597(input clk, f, e, input [2:0] i, j, input [7:0] d, output [31:0] o);
logic [3:0][7:0] v;
always_latch if (f) begin : p0 automatic logic [3:0] n = i + 0; n = n + 1; if (f && n >= 0 && (n < 1 || 0)) v[n[1:0]][d[1:0]] = d ^ i; end
always_latch if (1) begin : p1 if (!(i < 1) && !(i >= 2)) v[i][3:0] = ~d; end
always_latch if (e) begin : p2 if (i >= 2 && i < 4) v[i] = ~d; end
assign o = v;
endmodule
