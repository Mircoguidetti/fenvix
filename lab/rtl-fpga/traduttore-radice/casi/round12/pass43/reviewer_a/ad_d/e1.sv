module e1(input clk, input [3:0] s, input [3:0][7:0] d, input [1:0] a, output logic [7:0] y); // latch really there must be seen: field written only on a path
 typedef struct packed {logic v; logic [6:0] d;} e_t; e_t n [4]; always_latch for (int i=0;i<4;i++) begin if (s[i]) begin n[i].v = 1; n[i].d = d[i][6:0]; end else n[i].v = 0; if (s[3]) n[i].d[0] = n[i].v; end assign y = n[a]; endmodule
