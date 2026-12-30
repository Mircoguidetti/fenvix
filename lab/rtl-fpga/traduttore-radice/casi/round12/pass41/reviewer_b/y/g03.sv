module g03(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4]; always_comb begin e n [4]; for (int i=0;i<4;i++) begin n[i].v = a[i]; n[i].d = b[7*i +: 7]; end for (int i=0;i<4;i++) if (n[i].v) n[q].d = n[q].d + n[i].d; y = n[s]; z = n[p]; end
endmodule
