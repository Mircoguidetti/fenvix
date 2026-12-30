module aw256(input clk, input [255:0] v, input [255:0][3:0] ix, input [255:0][7:0] d, output logic [15:0] o);
 logic [15:0] a [16]; logic [15:0] s;
 always_comb begin s = 0; for (int i = 0; i < 16; i++) a[i] = 0; for (int i = 0; i < 256; i++) begin if (v[i]) a[i % 16] = a[i % 16] + d[i]; s ^= a[ix[i]]; end end
 always_ff @(posedge clk) o <= s;
endmodule
