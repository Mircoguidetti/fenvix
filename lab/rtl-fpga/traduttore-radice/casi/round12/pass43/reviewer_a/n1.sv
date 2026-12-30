module n1(input clk, input [3:0] a, input [7:0] d, input [1:0] sel, op, output logic [7:0] y);
 typedef struct packed {logic v; logic [7:0] d;} e_t; e_t n [4];
 always_comb for (int i=0;i<4;i++) case (op)
   0: n[i] = '0;
   1: n[i] = '{v:1, d:d};
   default: begin n[i].d = d; n[i].v = a[i]; end
  endcase
 assign y = n[sel].d;
endmodule
module n2(input clk, input [3:0] a, input [7:0] d, input [1:0] sel, op, output logic [7:0] y);
 typedef struct packed {logic v; logic [7:0] d;} e_t; e_t n [4];
 always_comb for (int i=0;i<4;i++) begin n[i] = '0; if (sel == i) n[i].d = d; end
 assign y = n[sel].d;
endmodule
module n3(input clk, input [3:0] a, input [7:0] d, input [1:0] sel, op, output logic [7:0] y);
 typedef struct packed {logic v; logic [7:0] d;} e_t; e_t n [4];
 always_comb for (int i=0;i<4;i++) begin n[i] = '0; if (a[i]) begin n[i].d = d; if (d[0]) continue; n[i].v = 1; end end
 assign y = n[sel].d;
endmodule
module n4(input clk, input [3:0] a, input [7:0] d, input [1:0] sel, op, output logic [7:0] y);
 logic [7:0] n [4];
 always_comb for (int i=0;i<4;i++) begin n[i] = '0; if (a[i]) begin n[i] = d; if (d[0]) continue; n[i] = 1; end end
 assign y = n[sel];
endmodule
