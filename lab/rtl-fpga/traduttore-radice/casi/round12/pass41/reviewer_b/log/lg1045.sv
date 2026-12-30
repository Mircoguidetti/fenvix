module lg1045_0 #(parameter N=40)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; task automatic tk(inout logic [7:0] t [N], inout logic [7:0] x); t[q % N] = a; x = (t[3] ^ a); endtask
 logic [7:0] u [N]; always_ff @(posedge clk) begin automatic logic [7:0] y [N]; x = b; for (int i=0;i<N;i++) begin t[i] = r[i]; end if ((a[5] ^ b[7])) tk(t,x); case (c[4:3]) 0: begin if (c[2]) begin t[q % N] = b; t[q % N] = b; end t[p % N] = t[q % N]; if ((a[4] ^ b[4])) begin t[q % N][q[2:0]] = (p == 0); t[8] = b; t[p % N] = t[36] + 8'd1; end end 1: begin t[p % N] = a; end 2: ; default: begin if (c[4]) begin t[q % N] = t[38] + 8'd1; end x = (t[4] ^ a); t[p % N] = 8'd15; end endcase t[31] = t[1]; t[p % N] = r[9]; t[22] = t[q % N]; for (int i=N-1;i>=0;i--) begin if (c[i%8]) u[i] <= t[i]; else if (p == 3'(i%8)) u[(i+1)%N] <= x; end end assign r = u;
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1045_1 #(parameter N=8)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 always_comb begin x = b; for (int i=0;i<N;i++) t[i] = r[i]; x = t[q % N] + 8'd1; case (c[4:3]) 0: begin t[p % N] = t[p % N]; if (c[1]) begin t[p % N] = t[4]; for (int i1=0;i1<N;i1++) begin t[p % N] = r[i1]; t[(N-1-i1)][4:1] = (t[(i1>0?i1-1:0)] ^ a); end for (int i2=0;i2<N;i2++) begin t[p % N] = 8'd54; t[i2] = (x + t[i2]); end end end 1: begin t[5][q[2:0]] = c[5]; end 2: ; default: begin x = a; t[p % N] = 8'd86; t[p % N] = t[p % N] + 8'd1; end endcase t[0] = r[5]; for (int i3=0;i3<N;i3++) begin if ((p == 7)) begin t[0][q[2:0]] = (i3 > 1); end else begin for (int i4=0;i4<4;i4++) begin t[(N-1-i3)] = b; t[i3] = b; t[4] = (t[i4] ^ a); end case (a[1:0]) 0: begin t[q % N][3:0] = (x + t[7]); t[(N-1-i3)] = a; t[p % N][7:4] = (x + t[0]); end 1: begin t[i3] = t[i3] + 8'd1; end 2: ; default: begin t[(i3*3+1)%N] = a; x = 8'(i3*5); t[(i3>0?i3-1:0)][q[2:0]] = (i3 == 4); end endcase end if ((p == 0)) begin t[i3][q[2:0]] = (i3 == 4); if (c[7]) begin t[i3] = 8'd245; end else begin t[(i3*7+0)%N][3:0] = 8'(i3*2); t[2] = a; t[(i3>0?i3-1:0)] = t[(i3>0?i3-1:0)]; end end else begin x = b; end end end
 always_ff @(posedge clk) if (c[7]) for (int i=0;i<N;i++) r[i] <= t[i];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1045_2 #(parameter N=5)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; task automatic tk(inout logic [7:0] t [N], inout logic [7:0] x); for (int i5=0;i5<N;i5++) begin for (int i6=3-1;i6>=0;i6--) begin t[(i5+int'(p))%N] = a; t[(i6*7+3)%N][3:0] = (x + t[(i6>0?i6-1:0)]); end if ((i5 < int'(q))) begin t[p % N][5:2] = t[i5]; end else begin t[i5][q[2:0]] = i5[0]; t[i5] = a; end x = 8'd127; end t[1] = t[q % N] + 8'd1; endtask
 always_ff @(posedge clk) begin  begin x = b; if ((a[0] ^ b[5])) tk(t,x); t[3] = t[4]; t[p % N][q[2:0]] = (p == 6); t[q % N] = t[p % N]; if ((a[7] ^ b[3])) begin t[1] = t[p % N] + 8'd1; t[p % N] = r[q % N]; end else begin if (c[6]) begin t[p % N] = (x + t[p % N]); end else begin t[q % N] = a; t[0] = r[p % N]; end end end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (i != int'(p)) r[i] <= t[i] + 8'(i); else if (c[1]) r[i][3:0] <= a[3:0];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1045(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p,q, output logic [7:0] o[3], h[3]);
 lg1045_0 u0(.o(o[0]),.h(h[0]),.*);
 lg1045_1 u1(.o(o[1]),.h(h[1]),.*);
 lg1045_2 u2(.o(o[2]),.h(h[2]),.*);
endmodule
