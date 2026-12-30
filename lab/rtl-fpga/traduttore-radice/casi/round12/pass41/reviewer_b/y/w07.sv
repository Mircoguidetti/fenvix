module w07(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 typedef struct packed {logic v; logic [6:0] d;} e; e m [4], r [4]; always_ff @(posedge clk) r <= m; always_comb begin for (int i=0;i<4;i++) begin m[i].v = r[i].v & ~a[i]; m[i].d = r[i].d; end if (en) begin m[p].v = 1'b1; m[p].d = b[6:0]; end if (s[0]) m[q].d = m[p].d + 7'd1; end assign y = r[s]; assign z = r[0];
endmodule
