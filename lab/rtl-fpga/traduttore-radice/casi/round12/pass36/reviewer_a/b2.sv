// router with structs of arrays in ports, credits, generate ring, 
package p2; typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_e; typedef struct packed { logic [3:0] dst; logic [15:0] data; logic last; } pkt_t; typedef struct packed { pkt_t p; logic v; st_e st; } lk_t; endpackage
module node2 import p2::*; #(parameter logic [3:0] ID=0, CR=3)(input logic clk, rst_n, input lk_t i, output lk_t o, input pkt_t li, input logic lv, output logic lr, output pkt_t ej, output logic ejv, input logic crr, output logic crt);
 logic [1:0] c; st_e s, n; assign crt = i.v; assign lr = !i.v || i.p.dst==ID; 
 always_comb begin n = s; unique case (s) IDLE: if (lv) n = RUN; RUN: if (li.last && lr && lv) n = DONE; DONE: n = IDLE; default: n = IDLE; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin o <= '0; c <= CR; s <= IDLE; ej <= '0; ejv <= 0; end else begin s <= n; o.st <= n; ejv <= 0;
   if (i.v && i.p.dst == ID) begin ej <= i.p; ejv <= 1; end
   if (i.v && i.p.dst != ID) begin o.p <= i.p; o.v <= 1; end else if (lv && c != 0) begin o.p <= li; o.v <= 1; end else o.v <= 0;
   c <= c - 2'(lv && lr && c != 0) + 2'(crr && c != CR); end endmodule
module b2 import p2::*; #(parameter N=4)(input logic clk, rst_n, input pkt_t li [N], input logic [N-1:0] lv, output logic [N-1:0] lr, output pkt_t ej [N], output logic [N-1:0] ejv, output st_e s [N]);
 lk_t l [N]; logic [N-1:0] c;
 for (genvar g=0; g<N; g++) begin : r node2 #(.ID(g)) u(.clk,.rst_n,.i(l[g]),.o(l[(g+1)%N]),.li(li[g]),.lv(lv[g]),.lr(lr[g]),.ej(ej[g]),.ejv(ejv[g]),.crr(c[(g+1)%N]),.crt(c[g])); assign s[g]=l[g].st; end
endmodule
