module m07(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4]; always_ff @(posedge clk) r <= n; always_comb begin n = r; if (en && !n[p].v) begin n[p].v = 1; n[p].d = b[6:0]; end if (s[0]) n[q].d = n[p].d; end assign y = r[s]; assign z = r[0];
endmodule
