module lg1021_0 #(parameter N=34)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 always_comb begin x = b; for (int i=0;i<N;i++) t[i] = r[i]; t[q % N] = a; t[p % N] = x; if (c[0]) begin t[p % N] = t[p % N]; if (c[2]) begin if (c[0]) begin t[p % N][3:0] = a[3:0]; x = t[q % N] + 8'd1; end end else begin if (c[1]) begin t[1] = (x + t[22]); end x = b; case (c[4:3]) 0: begin x = t[10]; end 1: begin t[p % N] = r[q % N]; t[p % N] = x; end 2: ; default: begin t[30] = b; t[27][q[2:0]] = (a[0] ^ b[3]); end endcase end end t[q % N] = (x + t[q % N]); end
 always_ff @(posedge clk) for (int i=0;i<N;i++) r[i] <= t[i];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1021_1 #(parameter N=8)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; task automatic tk(inout logic [7:0] t [N], inout logic [7:0] x); t[7][q[2:0]] = c[3]; t[q % N] = (x + t[q % N]); endtask
 always_comb begin x = b; for (int i=0;i<N;i++) t[i] = r[i]; if (c[6]) tk(t,x); case (a[1:0]) 0: begin t[q % N] = t[4]; x = (x + t[p % N]); if (c[2]) begin t[p % N][q[2:0]] = c[4]; t[2][6:3] = (t[p % N] ^ a); end end 1: begin t[6] = t[q % N]; end 2: ; default: begin t[4] = t[p % N] + 8'd1; end endcase t[4] = t[q % N]; t[p % N][3:0] = (x + t[1]); for (int i1=N-1;i1>=0;i1--) begin t[i1][q[2:0]] = (i1 < int'(q)); case (a[1:0]) 0: begin t[p % N] = t[p % N] + 8'd1; t[q % N] = a; end 1: begin t[1][5:2] = r[(N-1-i1)]; t[(N-1-i1)] = 8'(i1*3); end 2: ; default: begin t[(N-1-i1)][q[2:0]] = i1[0]; t[p % N] = x; t[i1] = b; end endcase end end
 always_ff @(posedge clk) if (c[7]) for (int i=0;i<N;i++) r[i] <= t[i];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1021_2 #(parameter N=5)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 always_ff @(posedge clk) begin if (rst) foreach (r[i]) t[i] = 8'(i*5); else  begin x = b; for (int i2=0;i2<N;i2++) begin for (int i3=2-1;i3>=0;i3--) begin t[i3] = t[i2]; end x = 8'd50; for (int i4=0;i4<4;i4++) begin if ((i4 > 3)) break; t[1] = t[(N-1-i2)] + 8'd1; if (i4[0]) continue; end end t[p % N] = t[3]; case (c[4:3]) 0: begin t[q % N] = t[p % N]; if ((p == 2)) begin for (int i6=0;i6<2;i6++) begin t[i6] = 8'(i6*7); x = 8'd100; end end else begin for (int i5=0;i5<3;i5++) begin t[(N-1-i5)] = 8'(i5*7); end if ((a[6] ^ b[1])) begin t[1] = (t[0] ^ a); t[0] = a; t[0] = (x + t[q % N]); end end end 1: begin t[3] = a; end 2: ; default: begin for (int i7=0;i7<N;i7++) begin t[i7][q[2:0]] = (i7 == int'(p)); for (int i8=0;i8<4;i8++) begin t[p % N] = 8'(i7*2); t[i8][q[2:0]] = (i7 > 7); end end end endcase if (c[3]) begin for (int i9=0;i9<2;i9++) begin t[p % N][q[2:0]] = i9[0]; for (int i10=4-1;i10>=0;i10--) begin t[q % N] = 8'd48; t[i10] = 8'(i10*5); end end t[p % N][5:2] = t[q % N]; case (c[4:3]) 0: begin t[q % N] = t[q % N]; for (int i11=0;i11<N;i11++) begin t[(N-1-i11)][q[2:0]] = (i11 < int'(q)); t[(i11*3+4)%N] = (t[i11] ^ a); end end 1: begin if (c[7]) begin t[q % N] = a; end else begin t[0][6:3] = 8'd61; x = b; t[p % N][q[2:0]] = c[0]; end t[p % N] = t[q % N]; if (c[6]) begin t[1] = b; t[4] = (x + t[p % N]); t[2] = a; end else begin t[q % N] = (x + t[4]); x = a; t[4] = r[q % N]; end end 2: ; default: begin t[1] = t[q % N]; end endcase end end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (i != int'(p)) r[i] <= t[i] + 8'(i); else if (c[1]) r[i][3:0] <= a[3:0];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg1021(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p,q, output logic [7:0] o[3], h[3]);
 lg1021_0 u0(.o(o[0]),.h(h[0]),.*);
 lg1021_1 u1(.o(o[1]),.h(h[1]),.*);
 lg1021_2 u2(.o(o[2]),.h(h[2]),.*);
endmodule
