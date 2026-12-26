module _pe #(parameter ID = 0, W = 8)(input clk, input [W-1:0] d, input [3:0] i, output logic [W-1:0] q); always_ff @(posedge clk) if (i < W) q[i] <= d[0] ^ ID[0]; endmodule

module _q #(parameter W = 8)(input clk, input [15:0] d, input [4:0] i, output logic [15:0] q); logic [W-1:0] v; always_ff @(posedge clk) begin v <= v + d; if (i < W) v[i] <= d[1]; if (i + 1 < W) v[i + 1] <= d[2]; end assign q = v; endmodule







module g9(input clk, input [15:0] d, input [4:0] i, j, output logic [15:0] o); logic [4:0] k; always_ff @(posedge clk) begin k = i; if (k < 16) begin k = k + 1; o[k] <= 0; end end endmodule



