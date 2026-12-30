module lg1050_0 #(parameter N=8)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; task automatic tk(inout logic [7:0] t [N], inout logic [7:0] x); t[6] = t[7] + 8'd1; t[3] = 8'd2; endtask
 always_ff @(posedge clk) begin  begin x = b; if (c[7]) tk(t,x); t[1] = t[p % N]; for (int i1=0;i1<N;i1++) begin case (p[1:0]) 0: begin case (a[1:0]) 0: begin t[i1] = t[(i1+int'(p))%N] + 8'd1; t[(i1+int'(p))%N] = r[p % N]; t[(i1+int'(p))%N] = t[(i1>0?i1-1:0)]; end 1: begin t[(i1+int'(p))%N] = b; end 2: ; default: begin t[i1] = a; t[(i1>0?i1-1:0)] = (t[p % N] ^ a); end endcase end 1: begin t[(i1>0?i1-1:0)][q[2:0]] = (i1 < int'(q)); t[q % N][q[2:0]] = i1[0]; if ((i1 > 1)) break; end 2: ; default: begin x = 8'd158; t[p % N] = t[(i1+int'(p))%N]; end endcase if ((i1 < int'(q))) begin if ((i1 > 5)) begin x = b; end end else begin for (int i2=4-1;i2>=0;i2--) begin t[i2][q[2:0]] = (i2 == int'(p)); t[(i2>0?i2-1:0)] = t[q % N]; end case (p[1:0]) 0: begin x = b; t[3] = (x + t[p % N]); end 1: begin t[i1] = t[i1]; t[(i1>0?i1-1:0)][q[2:0]] = (i1 == int'(p)); end 2: ; default: begin t[i1] = 8'(i1*7); t[q % N] = x; t[p % N] = r[(N-1-i1)]; end endcase end end if ((p == 5)) begin for (int i3=0;i3<N;i3++) begin case (a[1:0]) 0: begin t[i3][q[2:0]] = c[3]; end 1: begin x = t[(N-1-i3)]; end 2: ; default: begin t[(N-1-i3)][q[2:0]] = (i3 > 7); t[(i3*3+4)%N] = (x + t[(i3*7+3)%N]); end endcase for (int i4=0;i4<2;i4++) begin x = r[i3]; t[i3] = a; end end t[p % N] = t[q % N] + 8'd1; end end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (i != int'(p)) r[i] <= t[i] + 8'(i); else if (c[1]) r[i][3:0] <= a[3:0];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1050_1 #(parameter N=5)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 always_comb begin x = b; for (int i=0;i<N;i++) t[i] = r[i]; t[q % N] = x; if (c[1]) begin if ((p == 2)) begin t[p % N] = (t[q % N] ^ a); end t[p % N] = t[0]; end else begin if ((a[4] ^ b[3])) begin t[q % N] = 8'd81; t[2] = (x + t[q % N]); end else begin x = b; x = 8'd65; x = t[q % N] + 8'd1; end end t[p % N] = t[p % N]; t[q % N] = t[p % N]; end
 always_ff @(posedge clk) if (rst) foreach (r[i]) r[i] <= 8'(i*5); else if (c[7]) for (int i=0;i<N;i++) r[i] <= t[i];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1050_2 #(parameter N=4)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 logic [7:0] u [N]; always_ff @(posedge clk) begin automatic logic [7:0] y [N]; x = b; for (int i=0;i<N;i++) begin t[i] = r[i]; end for (int i5=N-1;i5>=0;i5--) begin t[q % N] = b; case (a[1:0]) 0: begin t[i5] = 8'(i5*1); t[i5] = t[i5]; end 1: begin t[(i5>0?i5-1:0)][3:0] = t[i5]; end 2: ; default: begin t[(i5>0?i5-1:0)][7:4] = 8'(i5*8); end endcase end t[2] = t[3]; t[p % N] = (t[q % N] ^ a); for (int i=N-1;i>=0;i--) begin if (c[i%8]) u[i] <= t[i]; else if (p == 3'(i%8)) u[(i+1)%N] <= x; end end assign r = u;
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1050(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p,q, output logic [7:0] o[3], h[3]);
 lg1050_0 u0(.o(o[0]),.h(h[0]),.*);
 lg1050_1 u1(.o(o[1]),.h(h[1]),.*);
 lg1050_2 u2(.o(o[2]),.h(h[2]),.*);
endmodule
