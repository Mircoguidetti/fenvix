module lg10_0 #(parameter N=34)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 always_ff @(posedge clk) begin  begin x = b; if (c[5]) begin t[q % N] ^= (t[p % N] ^ a); t[9] = a; end else begin for (int i1=0;i1<N;i1++) begin x = x; t[i1] = t[(i1+int'(p))%N] + 8'd1; end if ((p == 5)) begin t[p % N] = 8'd18; t[p % N] = t[q % N]; t[q % N] = (x + t[q % N]); end else begin t[p % N] = 8'd222; t[q % N][q[2:0]] = (p == 2); end for (int i2=0;i2<N;i2++) begin t[(i2+int'(p))%N] = (t[p % N] ^ a); t[(i2*7+2)%N][6:3] = (t[(i2+int'(p))%N] ^ a); t[p % N] = (x + t[i2]); end end if (c[0]) begin t[27] ^= (t[19] ^ a); end else begin for (int i3=0;i3<N;i3++) begin t[(N-1-i3)][q[2:0]] = (i3 > 6); t[(i3>0?i3-1:0)] = (t[i3] ^ a); t[i3] = a; end if (c[7]) begin t[q % N] = t[30] + 8'd1; t[q % N] = r[20]; end else begin t[11] = x; t[p % N] = (x + t[p % N]); t[q % N] = (x + t[p % N]); end end if ((p == 2)) begin for (int i5=0;i5<N;i5++) begin t[p % N] = 8'd242; t[i5] = t[(N-1-i5)]; end t[q % N] = (x + t[p % N]); t[5] = r[p % N]; end else begin for (int i4=N-1;i4>=0;i4--) begin t[q % N][q[2:0]] = (a[6] ^ b[7]); t[(i4+int'(p))%N] = (x + t[i4]); t[i4] = 8'd244; end t[q % N] = r[19]; end end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (i != int'(p)) r[i] <= t[i] + 8'(i); else if (c[1]) r[i][3:0] <= a[3:0];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg10_1 #(parameter N=4)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 logic [7:0] u [N]; always_ff @(posedge clk) begin automatic logic [7:0] y [N]; x = b; for (int i=0;i<N;i++) begin t[i] = r[i]; end t[0] ^= a; if ((a[0] ^ b[7])) begin t[p % N] = x; if ((a[4] ^ b[5])) begin t[q % N] = t[q % N] + 8'd1; t[p % N] = x; end else begin t[1] = 8'd227; end end for (int i=N-1;i>=0;i--) begin if (c[i%8]) u[i] <= t[i]; else if (p == 3'(i%8)) u[(i+1)%N] <= x; end end assign r = u;
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg10_2 #(parameter N=5)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 logic [7:0] u [N]; always_ff @(posedge clk) begin automatic logic [7:0] y [N]; x = b; for (int i=0;i<N;i++) begin t[i] = r[i]; end t[p % N] = 8'd223; if (c[1]) begin t[p % N] ^= t[q % N] + 8'd1; if (c[7]) begin t[q % N] = r[3]; t[q % N] = b; end else begin t[p % N] = (t[2] ^ a); t[q % N][q[2:0]] = c[0]; x = a; end if ((a[6] ^ b[6])) begin t[2][5:2] = r[p % N]; end else begin t[0][5:2] = r[p % N]; t[q % N] = (x + t[p % N]); end end else begin t[3] = (x + t[4]); end case (c[4:3]) 0: begin if ((p == 6)) begin t[0] = x; t[p % N] = t[3] + 8'd1; end else begin t[1] = b; end case (a[1:0]) 0: begin t[p % N] = t[p % N]; t[q % N][q[2:0]] = (p == 2); t[p % N][q[2:0]] = c[7]; end 1: begin t[p % N] = (t[4] ^ a); t[q % N] = x; end 2: ; default: begin x = t[q % N]; t[q % N] = b; t[1][7:4] = b; end endcase end 1: begin for (int i6=0;i6<N;i6++) begin t[(i6*5+1)%N] = r[i6]; t[(i6>0?i6-1:0)][q[2:0]] = c[5]; end x = (t[q % N] ^ a); end 2: ; default: begin t[q % N] = a; case (p[1:0]) 0: begin x = (t[4] ^ a); t[3][q[2:0]] = (a[1] ^ b[7]); t[0] = x; end 1: begin t[q % N] = r[4]; t[p % N] = t[4] + 8'd1; end 2: ; default: begin t[q % N] = 8'd135; t[0] = a; end endcase end endcase for (int i=N-1;i>=0;i--) begin if (c[i%8]) u[i] <= t[i]; else if (p == 3'(i%8)) u[(i+1)%N] <= x; end end assign r = u;
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg10(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p,q, output logic [7:0] o[3], h[3]);
 lg10_0 u0(.o(o[0]),.h(h[0]),.*);
 lg10_1 u1(.o(o[1]),.h(h[1]),.*);
 lg10_2 u2(.o(o[2]),.h(h[2]),.*);
endmodule
