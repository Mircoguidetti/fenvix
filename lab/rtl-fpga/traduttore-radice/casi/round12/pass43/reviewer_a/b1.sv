module b1(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, output logic [4:0] y);
 typedef struct packed {logic v; logic [3:0] tag;} e_t; e_t n [4];
 always_comb for (int i=0;i<4;i++) {n[i].v, n[i].tag} = {b[i], t[i]};
 assign y = n[sel];
endmodule
module b2(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, output logic [4:0] y);
 logic [3:0] c; logic [3:0][3:0] s; 
 always_comb for (int i=0;i<4;i++) {c[i], s[i]} = b[i] + t[i];
 assign y = {c[sel], s[sel]};
endmodule
module b3(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, output logic [4:0] y);
 logic c [4]; logic [3:0] s [4]; 
 always_ff @(posedge clk) for (int i=0;i<4;i++) {c[i], s[i]} <= b[i] + t[i];
 assign y = {c[sel], s[sel]};
endmodule
module b4(input clk, input [3:0] b, input [3:0][3:0] t, input [1:0] sel, output logic [4:0] y);
 logic c [4]; logic [3:0] s [4]; 
 for (genvar i=0;i<4;i++) assign {c[i], s[i]} = b[i] + t[i];
 assign y = {c[sel], s[sel]};
endmodule
