// t - clk=2
// always_comb building arrays of unpacked/packed structs field by field with paths
package p; typedef struct packed {logic v; logic [3:0] tag; logic [10:0] d;} e_t; typedef struct packed {logic [1:0] k; e_t [1:0] s;} q_t; endpackage
module t import p::*; (input clk, rst_n, input logic [3:0] wv, input logic [3:0][1:0] wi, input e_t [3:0] wd, input logic flush, mode, input [1:0] sel, output logic [63:0] y, output logic [35:0] z);
 e_t q [4], n [4]; q_t m [4], mn [4];
 always_comb begin
  for (int i=0;i<4;i++) begin
   if (flush) begin n[i].v = 1'b0; n[i].tag = '0; n[i].d = q[i].d; end
   else begin n[i].tag = q[i].tag; n[i].d = q[i].d; n[i].v = q[i].v; if (wv[i]) begin n[i].tag = wd[i].tag; n[i].d[4:0] = wd[i].d[4:0]; end end
   if (mode && !flush) n[wi[i]].v = 1'b1;
  end
  foreach (mn[i]) begin case (sel) 0: begin mn[i].k = m[i].k + 1; mn[i].s = m[i].s; end 1: begin mn[i].s[0] = wd[i]; mn[i].s[1] = m[i].s[0]; mn[i].k = '0; end
    2: begin mn[i] = m[i]; mn[i].s[wi[i][0]].tag = 4'(i); end default: begin mn[i].k = 2'd3; for (int j=0;j<2;j++) begin mn[i].s[j].v = ~m[i].s[j].v; mn[i].s[j].tag = m[i].s[1-j].tag; mn[i].s[j].d = {m[i].s[j].d[9:0], wv[i]}; end end endcase end
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '{default:'0}; m <= '{default:'0}; end else begin q <= n; m <= mn; end
 assign y = {q[3],q[2],q[1],q[0]}; assign z = mn[wi[0]];
endmodule
