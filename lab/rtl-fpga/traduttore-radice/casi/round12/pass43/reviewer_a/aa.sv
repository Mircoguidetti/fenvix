//@@
module a1(input clk, input [3:0] a, input [15:0][7:0] d, output logic [15:0][7:0] q, output logic [7:0] y); // locals in functions/tasks, arrays by output
 task automatic step(input int i, inout logic [15:0][7:0] v); if (v[i] > v[i+1]) {v[i], v[i+1]} = {v[i+1], v[i]}; endtask
 logic [15:0][7:0] v; always_comb begin v = d; for (int s=0;s<4;s++) for (int i=0;i<15;i++) step(i, v); end always_ff @(posedge clk) q <= v; assign y = v[a]; endmodule
//@@
module a2(input clk, input [3:0] a, input [7:0] d [16], output logic [7:0] q [16], output logic [7:0] y); logic [7:0] v [16]; logic [7:0] t; always_comb begin v = d; for (int s=0;s<4;s++) for (int i=0;i<15;i++) if (v[i] > v[i+1]) begin t = v[i]; v[i] = v[i+1]; v[i+1] = t; end end always_ff @(posedge clk) q <= v; assign y = v[a]; endmodule
//@@
module a3(input clk, input [1:0] m, input [3:0][3:0][7:0] a, b, output logic [3:0][3:0][17:0] c); always_ff @(posedge clk) for (int i=0;i<4;i++) for (int j=0;j<4;j++) begin automatic logic [17:0] s = 0; for (int k=0;k<4;k++) begin if (m[0] && k==i) continue; if (m[1] && k>j) break; s += a[i][k]*b[k][j]; end c[i][j] <= s; end endmodule
//@@
module a4(input clk, rst, input [7:0] d, input [2:0] s, output logic [7:0] y, output logic [3:0] n); typedef struct packed {logic [3:0][7:0] l; logic [1:0] p;} t_t; t_t [1:0] st, nx; always_comb begin nx = st; for (int i=0;i<2;i++) begin nx[i].l[st[i].p] = d + 8'(i); if (s[i]) nx[i].p = st[i].p + 1; for (int k=0;k<4;k++) if (nx[i].l[k][0]) nx[i].l[k][7:4] = nx[i].l[(k+1)%4][3:0]; end end always_ff @(posedge clk) if (rst) st <= '0; else st <= nx; assign y = st[s[0]].l[s[2:1]]; assign n = {st[1].p, st[0].p}; endmodule
//@@
module a5(input clk, input [7:0] v, input [7:0][3:0] k, output logic [15:0] h, output logic [15:0][2:0] w); always_comb begin h='0; w='x; for (int i=7;i>=0;i--) if (v[i]) begin h[k[i]] = 1; w[k[i]] = 3'(i); end end endmodule
//@@
module a6(input clk, rst, input [2:0] cmd, input [7:0] x, output logic [7:0] acc, output logic busy); typedef enum {I, L, M, D} s_e; s_e s, n; logic [7:0] r [2], rn [2]; logic [2:0] c, cn; always_comb begin n=s; cn=c; foreach (r[i]) rn[i]=r[i]; busy=1; case (s) I: begin busy=0; if (cmd[0]) begin n=L; cn=0; end end L: begin rn[c[0]] = x; cn=c+1; if (c==1) n=M; end M: begin rn[0] = rn[0]*rn[1] + 8'(c); if (cmd[1]) rn[1][3:0] = rn[0][7:4]; cn=c-1; if (c==0) n=D; end D: n = cmd[2] ? L : I; endcase end always_ff @(posedge clk) if (rst) begin s<=I; c<=0; r<='{default:0}; end else begin s<=n; c<=cn; r<=rn; end assign acc=r[0]; endmodule
//@@
module a7(input clk, input [2:0] s, input [31:0] x, output logic [31:0] y, z); logic [3:0][7:0] b; always_comb begin b = x; case (s) 0: b[0] = b[1]; 1: {b[3],b[2]} = {b[2],b[3]}; 2: b = {<<8{x}}; 3: b[s[1:0]-:2] = 16'hbeef; 4: for (int i=0;i<4;i++) b[i] = {<<{b[i]}}; default: b[1+:2] = b[2+:2]; endcase y = b; end always_ff @(posedge clk) begin z[31:16] <= z[15:0]; z[15:0] <= y[15:0]; if (s[0]) z[s*4+:4] <= y[3:0]; end endmodule
//@@
module a8(input clk, en, input [3:0] i, input [7:0] d, output [7:0] y, o2); logic [7:0] m [16]; initial for (int k=0;k<16;k++) m[k] = 8'(k*k); logic [7:0] r; always_ff @(posedge clk) begin if (en) begin m[i] <= d; m[i][0] <= ~d[0]; if (d[7]) m[i ^ 1][7:4] <= d[3:0]; end r <= m[i]; end assign y=r; assign o2=m[i^4'd1]; endmodule
