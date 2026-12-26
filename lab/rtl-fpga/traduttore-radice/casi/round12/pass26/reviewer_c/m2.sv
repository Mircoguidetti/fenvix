module m2(input clk, en, input [7:0] a, b, output logic [7:0] q, r);
logic [31:0] m[16];
always @(posedge clk) begin if (a[0]) m[b[3:0]][15:8] <= a; if (a[1]) m[b[3:0]][b[7:6]*8 +: 8] <= b; end
always @(posedge en) q <= m[a[7:4]][b[1:0]*8 +: 8];
always_latch if (!en) r = m[b[3:0]][7:0];
endmodule
