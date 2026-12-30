module w06(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 typedef struct packed {logic v; logic [6:0] d;} e; e m [4]; always_comb begin for (int i=0;i<4;i++) begin m[i].v = a[i]; m[i].d = b[7*i +: 7]; end if (en) m[p].v = 1'b0; y = '0; for (int i=0;i<4;i++) if (m[i].v) y = m[i]; z = m[1]; end
endmodule
