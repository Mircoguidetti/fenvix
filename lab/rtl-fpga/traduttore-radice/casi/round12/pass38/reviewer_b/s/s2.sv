module s2(input clk, input we, input [7:0] wa, input [63:0] d, input [63:0] k, output logic hit, output logic [7:0] ix, output logic [8:0] n);
 logic [255:0][63:0] t; logic [255:0] v, m; always_ff @(posedge clk) if (we) begin t[wa] <= d; v[wa] <= 1; end
 always_comb begin for (int i = 0; i < 256; i++) m[i] = v[i] && t[i] == k; end
 always_ff @(posedge clk) begin hit <= |m; ix <= 0; n <= $countones(m); for (int i = 255; i >= 0; i--) if (m[i]) ix <= i; end
endmodule