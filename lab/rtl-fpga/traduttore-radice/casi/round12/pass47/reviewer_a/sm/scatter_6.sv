module t(input clk, input [5:0] v, input [5:0][2:0] ix, input [5:0][31:0] d, output logic [5:0][31:0] q, g);
logic [31:0] o [6]; logic hit [6];
always_comb begin for (int i = 0; i < 6; i++) begin o[i] = q[i]; hit[i] = 0; end for (int i = 0; i < 6; i++) if (v[i] && !hit[ix[i]]) begin o[ix[i]] = d[i]; hit[ix[i]] = 1; end end
always_ff @(posedge clk) begin for (int i = 0; i < 6; i++) begin q[i] <= o[i]; g[i] <= o[ix[i]]; end end
endmodule
