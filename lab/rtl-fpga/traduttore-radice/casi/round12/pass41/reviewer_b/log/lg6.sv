module lg6_0 #(parameter N=34)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 always_ff @(posedge clk) begin if (rst) foreach (r[i]) t[i] = 8'(i*5); else  begin x = b; t[q % N] = (x + t[6]); for (int i1=4-1;i1>=0;i1--) begin for (int i2=3-1;i2>=0;i2--) begin t[p % N][q[2:0]] = (p == 3); t[i1] = 8'(i1*7); end end for (int i3=N-1;i3>=0;i3--) begin for (int i4=2-1;i4>=0;i4--) begin t[i4][q[2:0]] = (i3 < int'(q)); t[(N-1-i3)] = x; t[18] = b; end t[q % N] = (t[i3] ^ a); end end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (i != int'(p)) r[i] <= t[i] + 8'(i); else if (c[1]) r[i][3:0] <= a[3:0];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg6_1 #(parameter N=8)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; task automatic tk(inout logic [7:0] t [N], inout logic [7:0] x); if (c[4]) begin if (c[7]) begin t[6][q[2:0]] = c[5]; end else begin t[2][q[2:0]] = (p == 6); end end else begin case (c[4:3]) 0: begin t[q % N] = t[p % N]; t[q % N][6:3] = a[3:0]; end 1: begin t[5][4:1] = r[p % N]; t[6][7:4] = r[p % N]; end 2: ; default: begin t[q % N][6:3] = (x + t[p % N]); t[5][3:0] = t[p % N] + 8'd1; end endcase if (c[0]) return; end if ((p == 0)) begin t[7] = (t[p % N] ^ a); t[0] ^= x; end else begin if ((p == 4)) return; end endtask
 always_comb begin x = b; for (int i=0;i<N;i++) t[i] = r[i]; tk(t,x); case (a[1:0]) 0: begin for (int i5=0;i5<N;i5++) begin t[i5] = t[q % N]; t[(i5*5+4)%N][q[2:0]] = (a[5] ^ b[4]); end end 1: begin t[7] = t[q % N] + 8'd1; t[0] = x; t[p % N][q[2:0]] = (a[5] ^ b[1]); end 2: ; default: begin for (int i6=0;i6<N;i6++) begin t[0][q[2:0]] = (i6 == 0); t[(i6+int'(p))%N] = r[p % N]; end if (c[4]) begin t[1][q[2:0]] = c[5]; end else begin t[5][q[2:0]] = c[4]; t[p % N] = b; end end endcase t[q % N] = t[p % N] + 8'd1; t[4] ^= r[0]; t[5][q[2:0]] = c[5]; if ((a[5] ^ b[3])) tk(t,x); end
 always_ff @(posedge clk) if (rst) foreach (r[i]) r[i] <= 8'(i*5); else if (c[7]) for (int i=0;i<N;i++) r[i] <= t[i];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg6_2 #(parameter N=8)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; task automatic tk(inout logic [7:0] t [N], inout logic [7:0] x); for (int i9=N-1;i9>=0;i9--) begin for (int i10=4-1;i10>=0;i10--) begin x = 8'd144; t[(N-1-i10)][4:1] = t[i9] + 8'd1; end end if ((p == 3)) begin t[q % N] ^= (x + t[p % N]); if ((p == 4)) begin t[p % N] = x; end else begin t[q % N] = b; t[7] = a; end t[q % N] = b; end endtask
 logic [7:0] u [N]; always_ff @(posedge clk) begin automatic logic [7:0] y [N]; x = b; for (int i=0;i<N;i++) begin t[i] = r[i]; end tk(t,x); if (c[3]) begin case (p[1:0]) 0: begin t[q % N] = t[p % N] + 8'd1; end 1: begin t[p % N] = t[q % N]; t[p % N][q[2:0]] = (a[7] ^ b[3]); end 2: ; default: begin t[q % N] = t[p % N] + 8'd1; t[q % N] = (x + t[4]); end endcase t[p % N] = (x + t[5]); if (c[0]) begin t[p % N] = 8'd103; t[p % N] = r[7]; t[p % N] = (x + t[6]); end end else begin t[3] = r[p % N]; t[1] ^= t[6] + 8'd1; end if (c[2]) begin t[q % N] ^= r[p % N]; if (c[5]) begin t[6] = a; t[7] = a; end for (int i8=0;i8<N;i8++) begin x = (x + t[7]); x = b; t[q % N][3:0] = t[i8]; end end else begin t[3] = x; for (int i7=0;i7<N;i7++) begin t[i7] = r[(i7+int'(p))%N]; t[(i7*3+2)%N] = (x + t[p % N]); end end x = r[q % N]; for (int i=N-1;i>=0;i--) begin if (c[i%8]) u[i] <= t[i]; else if (p == 3'(i%8)) u[(i+1)%N] <= x; end end assign r = u;
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg6(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p,q, output logic [7:0] o[3], h[3]);
 lg6_0 u0(.o(o[0]),.h(h[0]),.*);
 lg6_1 u1(.o(o[1]),.h(h[1]),.*);
 lg6_2 u2(.o(o[2]),.h(h[2]),.*);
endmodule
