module _pe #(parameter ID = 0, W = 8)(input clk, input [W-1:0] d, input [3:0] i, output logic [W-1:0] q); always_ff @(posedge clk) if (i < W) q[i] <= d[0] ^ ID[0]; endmodule

module _q #(parameter W = 8)(input clk, input [15:0] d, input [4:0] i, output logic [15:0] q); logic [W-1:0] v; always_ff @(posedge clk) begin v <= v + d; if (i < W) v[i] <= d[1]; if (i + 1 < W) v[i + 1] <= d[2]; end assign q = v; endmodule

module g3(input clk, input [15:0] d, input [4:0] i, output logic [15:0] o); logic [3:0] m [5]; always_ff @(posedge clk) begin for (int k = 0; k < 3; k++) if (i + k < 5) m[i + k] <= d[4*k +: 4]; end assign o = {m[0], m[1], m[2], m[4] ^ m[3]}; endmodule









