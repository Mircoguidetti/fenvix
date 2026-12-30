// top s1a
// top s1b
// top s1c
// top s1d
// top s1e
// top s1f
// clocks and resets carried in a struct, a vector, an array, an enum index
typedef struct packed {logic clk; logic rst_n; logic en;} cr_t;
module s1a(input cr_t cr, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge cr.clk or negedge cr.rst_n) if (!cr.rst_n) q<=0; else if (cr.en) q<=q+d; endmodule
module leafs(input cr_t cr, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge cr.clk or negedge cr.rst_n) if (!cr.rst_n) q<=0; else if (cr.en) q<=q+d; endmodule
module s1b(input logic clk,rst_n, input logic [1:0] en, input logic [7:0] d, output logic [7:0] q,p); cr_t [1:0] c; for (genvar i=0;i<2;i++) assign c[i]='{clk:clk,rst_n:rst_n,en:en[i]}; leafs a(.cr(c[0]),.d,.q), b(.cr(c[1]),.d(q),.q(p)); endmodule
module s1c(input logic [1:0] ck, input logic rst_n, input logic [7:0] d, output logic [7:0] q,p); always_ff @(posedge ck[0] or negedge rst_n) if (!rst_n) q<=0; else q<=d; always_ff @(posedge ck[1] or negedge rst_n) if (!rst_n) p<=0; else p<=q; endmodule
module s1d(input logic clk [2], input logic rst_n, input logic [7:0] d, output logic [7:0] q,p); always_ff @(posedge clk[0] or negedge rst_n) if (!rst_n) q<=0; else q<=d; always_ff @(posedge clk[1] or negedge rst_n) if (!rst_n) p<=0; else p<=q; endmodule
module s1e(input logic clk, input logic arst_n [3], input logic [2:0][7:0] d, output logic [2:0][7:0] q); for (genvar i=0;i<3;i++) begin logic [1:0] s; always_ff @(posedge clk or negedge arst_n[i]) if (!arst_n[i]) s<=0; else s<={s[0],1'b1}; always_ff @(posedge clk or negedge s[1]) if (!s[1]) q[i]<=0; else q[i]<=d[i]^q[(i+1)%3]; end endmodule
module s1f(input logic clk, input cr_t cr [2], input logic [7:0] d, output logic [7:0] q [2]); for (genvar i=0;i<2;i++) always_ff @(posedge clk or negedge cr[i].rst_n) if (!cr[i].rst_n) q[i]<=8'(i); else if (cr[i].en) q[i]<=q[i]*3+d; endmodule
