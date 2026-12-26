module _pe #(parameter ID = 0, W = 8)(input clk, input [W-1:0] d, input [3:0] i, output logic [W-1:0] q); always_ff @(posedge clk) if (i < W) q[i] <= d[0] ^ ID[0]; endmodule

module _q #(parameter W = 8)(input clk, input [15:0] d, input [4:0] i, output logic [15:0] q); logic [W-1:0] v; always_ff @(posedge clk) begin v <= v + d; if (i < W) v[i] <= d[1]; if (i + 1 < W) v[i + 1] <= d[2]; end assign q = v; endmodule








module g10(input clk, input [15:0] d, input [4:0] i, j, output logic [15:0] o); function automatic logic [4:0] f(input logic [4:0] x); return x < 16 ? x : 5'd0; endfunction always_ff @(posedge clk) o[f(i)] <= d[0]; endmodule


