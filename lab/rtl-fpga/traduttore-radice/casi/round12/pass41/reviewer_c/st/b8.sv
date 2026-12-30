module b8(input clk, input [7:0] d, input v, output logic [15:0] q); logic [15:0] acc; logic [15:0] t;
always_ff @(posedge clk) begin t = acc; for (int i = 0; i < 8; i++) if (d[i]) t += 16'(1 << i); if (v) acc = 0; else acc = t; q <= t; end endmodule
