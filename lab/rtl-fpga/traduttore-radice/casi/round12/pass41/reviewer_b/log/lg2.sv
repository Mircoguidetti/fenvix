module lg2_0 #(parameter N=4)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; task automatic tk(inout logic [7:0] t [N], inout logic [7:0] x); case (a[1:0]) 0: begin t[q % N] = x; t[q % N][4:1] = b; end 1: begin if ((a[3] ^ b[5])) begin t[p % N] = t[q % N] + 8'd1; t[p % N] = b; end else begin t[2][4:1] = r[0]; t[p % N] = b; end if ((a[5] ^ b[3])) return; end 2: ; default: begin case (p[1:0]) 0: begin x = t[p % N]; t[q % N] = (t[p % N] ^ a); end 1: begin t[p % N] = b; t[q % N] = 8'd89; end 2: ; default: begin t[p % N][6:3] = t[3]; end endcase if (c[2]) begin t[p % N] = a; t[q % N][6:3] = x; x = t[q % N] + 8'd1; end else begin x = (t[1] ^ a); t[q % N][7:4] = (t[p % N] ^ a); end if ((p == 4)) return; end endcase if ((p == 7)) begin if ((a[7] ^ b[3])) begin t[3] = (x + t[p % N]); t[p % N][3:0] = b; end case (c[4:3]) 0: begin t[1] = a; t[p % N] = (x + t[1]); end 1: begin t[0] = x; end 2: ; default: begin t[p % N][3:0] = 8'd15; end endcase end endtask
 always_comb begin x = b; for (int i=0;i<N;i++) t[i] = r[i]; if (c[1]) tk(t,x); for (int i1=0;i1<N;i1++) begin if ((a[0] ^ b[0])) begin t[0] = (x + t[(i1+int'(p))%N]); x = a; end else begin t[2][q[2:0]] = (i1 < int'(q)); t[(i1*3+1)%N] = x; x = b; end end if (c[6]) begin if (c[7]) begin t[p % N][4:1] = b; t[3] = t[3] + 8'd1; end else begin t[p % N] = x; end if (c[7]) begin t[q % N] = t[q % N] + 8'd1; t[p % N][4:1] = 8'd146; t[p % N][7:4] = t[q % N] + 8'd1; end if (c[7]) begin t[p % N][6:3] = (x + t[p % N]); t[p % N] = r[q % N]; end end else begin t[1] = (t[3] ^ a); end t[q % N] = (t[q % N] ^ a); if (c[4]) tk(t,x); end
 always_ff @(posedge clk) if (rst) foreach (r[i]) r[i] <= 8'(i*5); else for (int i=0;i<N;i++) r[i] <= t[i];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg2_1 #(parameter N=8)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 always_ff @(posedge clk) begin  begin x = b; t[q % N] = (x + t[q % N]); if (c[6]) begin if (c[2]) begin x = t[3]; t[p % N] = x; end end t[p % N] = t[p % N]; if (c[3]) begin t[3] ^= r[p % N]; t[4] ^= 8'd186; end else begin if (c[0]) begin t[p % N][6:3] = (x + t[6]); t[6] = 8'd221; x = r[p % N]; end case (c[4:3]) 0: begin t[p % N] = b; end 1: begin t[q % N] = r[p % N]; end 2: ; default: begin t[p % N] = (x + t[2]); t[3][7:4] = r[q % N]; end endcase end end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (i != int'(p)) r[i] <= t[i] + 8'(i); else if (c[1]) r[i][3:0] <= a[3:0];
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg2_2 #(parameter N=5)(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p, q, output logic [7:0] o, output logic [7:0] h);
 logic [7:0] t [N]; logic [7:0] r [N]; logic [7:0] x; 
 logic [7:0] u [N]; always_ff @(posedge clk) begin automatic logic [7:0] y [N]; x = b; for (int i=0;i<N;i++) begin t[i] = r[i]; end t[1] = r[p % N]; case (a[1:0]) 0: begin for (int i2=0;i2<N;i2++) begin t[i2] = b; end end 1: begin if (c[5]) begin t[p % N] = (t[0] ^ a); t[q % N][7:4] = b; t[4] = (t[1] ^ a); end t[p % N] = 8'd123; end 2: ; default: begin case (c[4:3]) 0: begin t[0] = t[3]; x = (x + t[p % N]); t[4][7:4] = t[p % N] + 8'd1; end 1: begin t[q % N] = x; t[q % N] = 8'd95; end 2: ; default: begin x = (x + t[p % N]); t[3] = t[p % N] + 8'd1; t[p % N] = (t[q % N] ^ a); end endcase end endcase for (int i3=0;i3<N;i3++) begin for (int i4=0;i4<2;i4++) begin t[(i3>0?i3-1:0)] = a; end x = 8'd141; end t[0] = (x + t[p % N]); for (int i=N-1;i>=0;i--) begin if (c[i%8]) u[i] <= t[i]; else if (p == 3'(i%8)) u[(i+1)%N] <= x; end end assign r = u;
 always_comb begin h = 0; for (int i=0;i<N;i++) h = {h[6:0],h[7]} ^ r[i]; end assign o = r[p%N];
endmodule
module lg2(input logic clk, rst, input logic [7:0] a,b,c, input logic [2:0] p,q, output logic [7:0] o[3], h[3]);
 lg2_0 u0(.o(o[0]),.h(h[0]),.*);
 lg2_1 u1(.o(o[1]),.h(h[1]),.*);
 lg2_2 u2(.o(o[2]),.h(h[2]),.*);
endmodule
