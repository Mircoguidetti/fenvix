module leaf #(parameter W=8, M=0)(input logic c, rn, input logic [W-1:0] d, input logic e, output logic [W-1:0] q, output logic f); logic [W-1:0] n; always_comb begin n=q; case (M) 0: if (e) n=d; 1: if (e) n=q+d; 2: begin n={q[W-2:0],e}; if (d[0]) n=n^d; end default: for (int i=0;i<W;i++) if (d[i]&&e) n[i]=~q[W-1-i]; endcase end always_ff @(posedge c or negedge rn) if (!rn) q<=W'(M); else q<=n; assign f=^n; endmodule
module gate(input logic c, e, output logic g); logic l; always_latch if (!c) l<=e; assign g=c&l; endmodule
module cdc #(parameter W=1)(input logic c, rn, input logic [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge c or negedge rn) if (!rn) {q,m}<='0; else {q,m}<={m,d}; endmodule
module t(input logic clk, ck2, ck3, rn, s, input logic [15:0] a, b, input logic [2:0] k, output logic [15:0] o0, o1, o2, o3, output logic [7:0] fl);
 function automatic logic [15:0] ff1(input logic [15:0] x, y, input logic m); logic [15:0] z; z = m ? x : y; for (int i=0;i<16;i+=1) z[i] = z[i] ^ x[15-i]; return z + y; endfunction
 task automatic tk(input logic [15:0] x, inout logic [15:0] y, output logic z); y = y + x; z = y < x; if (z) y = ~y; endtask
 logic [15:0] q0,q1,q2,q3,w0,w1,x0; logic f0,f1,f2,g0,g1; logic r2,r3; logic [1:0] sy; logic [15:0] cq;
 cdc #(1) rs2(ck2,rn,1'b1,r2); cdc #(1) rs3(ck3,rn,1'b1,r3); cdc #(16) cc(ck2,rn,q0,cq); cdc #(2) ss(clk,r2,{s,f0},sy);
 gate gg(clk,k[2],g0);
 leaf #(16,0) l0(g0,r3,w0,k[2],q0,f0); leaf #(16,0) l1(ck3,r3,w1,(q0 == q1),q1,f1);
 always_comb begin logic z; w0 = (a + b); z = 0; if (s) tk(q1, w0, z); else begin logic [15:0] t; t = q1; w0 = t ^ (q0 + q0); end if (z) w0 = ff1(w0, {b[7:0],q1[15:8]}, z); fl[0]=z; end
 always_comb begin w1 = '0; for (int i=0;i<16;i++) begin if (a[i]) begin w1 = {b[7:0],q1[15:8]}; w1[i] = ^q1; end else if (k[2]) w1[(i+1)%16] = k[2]; end end
 always_ff @(posedge ck3 or negedge rn) if (!rn) begin q2 <= '0; f2 <= 0; end else begin logic [15:0] v; logic z; v = q2; z=0; unique case (k[1:0]) 0: v = b; 1: tk(q1, v, z); 2: for (int i=0;i<4;i++) v = ff1(v, q1, v[i]); default: v = v + 1; endcase q2 <= v; f2 <= z; if (q1[2]) q2[4'(k)%16] <= (q0 < b); end
 always_ff @(negedge ck2) q3 <= (q0[1] ? q0 : q1);
 assign o0=q0^cq, o1=q1, o2=q2, o3=q3; assign fl[7:1]={f2,f1,f0,sy,r2,r3}; endmodule
