// chip pieces near the new code
package pk; typedef struct packed {logic v; logic [3:0] tag; logic [7:0] d; logic [2:0] cnt;} e_t; typedef e_t [3:0] row_t; endpackage
module q1 import pk::*; (input clk, rst, push, pop, flush, input [3:0] tag, input [7:0] d, input [1:0] wp, input [3:0] kill, output logic [7:0] y, output logic [3:0] vs);
 e_t q [4], n [4];
 always_comb begin
  for (int i=0;i<4;i++) begin
   n[i].v = q[i].v; n[i].tag = q[i].tag; n[i].d = q[i].d; n[i].cnt = q[i].cnt;
   if (q[i].v && q[i].cnt != 0) n[i].cnt = n[i].cnt - 1;
   if (kill[i]) begin n[i].v = 0; if (n[i].cnt[0]) n[i].d[7:4] = n[i].tag; else if (flush) n[i] = '0; end
  end
  if (push) begin n[wp].v = 1; n[wp].tag = tag; n[wp].d = d; n[wp].cnt = 7; end
  if (pop) for (int i=0;i<3;i++) begin n[i] = n[i+1]; n[i+1].v = 0; end
 end
 always_ff @(posedge clk or posedge rst) if (rst) for (int i=0;i<4;i++) q[i] <= '0; else q <= n;
 assign y = q[0].d; always_comb for (int i=0;i<4;i++) vs[i]=q[i].v;
endmodule
module q2 import pk::*; (input clk, rst, input [3:0] a, b, input [7:0] d, input [1:0] sel, op, output logic [31:0] y);
 e_t q [4], n [4];
 always_comb begin
  for (int i=0;i<4;i++) case (op)
   0: n[i] = q[i];
   1: begin n[i].v = a[i]; n[i].tag = 4'(i); n[i].d = q[i].d; n[i].cnt = q[i].cnt; if (b[i]) begin n[i].d = n[i].d + 1; if (a[i]) continue; n[i].cnt = 0; end end
   2: begin n[i] = '{v:1, tag:a, d:d, cnt:0}; if (sel == i) n[i].cnt = n[i].d[2:0]; end
   default: begin n[i].d = d; n[i].cnt = 3'(i); {n[i].v, n[i].tag} = {b[i], q[i].tag}; end
  endcase
 end
 always_ff @(posedge clk) if (rst) q <= '{default:'0}; else q <= n;
 assign y = 32'(q[sel]);
endmodule
// function returning a struct, with early return, written into array in both branches
module q3 import pk::*; (input clk, input [3:0] a, b, input [7:0] d, input [1:0] sel, output logic [15:0] y);
 function automatic e_t f(e_t x, logic k); f = x; if (k) begin f.v = 0; return f; end f.cnt = x.cnt + 1; f.d = f.d ^ {5'b0, f.cnt}; endfunction
 e_t n[4], q[4];
 always_comb for (int i=0;i<4;i++) begin if (a[i]) begin n[i] = f(q[i], b[i]); n[i].tag = 4'(i); end else begin n[i].v = 1; n[i].d = d; n[i].tag = a; n[i].cnt = 0; if (b[i]) n[i] = f(n[i], a[(i+1)%4]); end end
 always_ff @(posedge clk) q <= n; assign y = q[sel];
endmodule
// array element write through moving index inside the branch, before the constant ones
module q4 import pk::*; (input clk, input [3:0] a, b, input [7:0] d, input [1:0] s, w, output logic [15:0] y, z);
 e_t n[4], q[4];
 always_comb begin for (int i=0;i<4;i++) n[i]=q[i];
  if (a[0]) begin n[w].d = d; n[1].d = n[1].d + 1; n[2].v = 0; end else begin n[1].d = 5; n[2].v = b[1]; n[w].v = 1; n[1].cnt = n[w].d[2:0]; end
  if (b[0]) begin if (a[1]) n[1].v = 0; n[1].d[3:0] = n[2].tag; end else n[1].d = n[1].d << 1; z = n[1]; end
 always_ff @(posedge clk) q <= n; assign y = q[s];
endmodule
