module s4(input clk, input [63:0][15:0] d, input [63:0][5:0] sel, output logic [63:0][15:0] q);
 always_ff @(posedge clk) for (int i = 0; i < 64; i++) q[i] <= d[sel[i]] + q[(i + 7) % 64];
endmodule