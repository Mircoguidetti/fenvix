module aw128(input clk, input [127:0] v, input [127:0][3:0] ix, input [127:0][7:0] d, output logic [15:0] o);
 logic [15:0] a [16]; logic [15:0] s;
 always_comb begin s = 0; for (int i = 0; i < 16; i++) a[i] = 0; for (int i = 0; i < 128; i++) begin if (v[i]) a[i % 16] = a[i % 16] + d[i]; s ^= a[ix[i]]; end end
 always_ff @(posedge clk) o <= s;
endmodule
