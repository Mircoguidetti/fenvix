module m05(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4]; always_ff @(posedge clk) r <= n; always_comb begin foreach (n[i]) begin n[i].v = r[i].v; n[i].d = r[i].d; end if (en) n[p].v = !n[q].v; end assign y = r[s]; assign z = r[0];
endmodule
