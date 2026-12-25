// top=dsp clocks=clk=2
module cordic #(parameter W=16, N=12)(input clk, rst, input signed [W-1:0] xi, yi, zi, output signed [W-1:0] xo, yo, zo);
 logic signed [W+1:0] x[0:N], y[0:N]; logic signed [W-1:0] z[0:N];
 function automatic signed [W-1:0] atan(input int i); case(i) 0:return 16'sd8192; 1:return 16'sd4836; 2:return 16'sd2555; 3:return 16'sd1297; default: return W'(16'sd10430 >>> i); endcase endfunction
 always_ff @(posedge clk) begin x[0]<=xi; y[0]<=yi; z[0]<=zi; end
 for (genvar i=0;i<N;i++) begin : st always_ff @(posedge clk) if (rst) begin x[i+1]<='0; y[i+1]<='0; z[i+1]<='0; end else if (z[i]<0) begin x[i+1]<=x[i]+(y[i]>>>i); y[i+1]<=y[i]-(x[i]>>>i); z[i+1]<=z[i]+atan(i); end else begin x[i+1]<=x[i]-(y[i]>>>i); y[i+1]<=y[i]+(x[i]>>>i); z[i+1]<=z[i]-atan(i); end end
 assign xo = x[N]>>>2, yo=y[N][W+1:2], zo=z[N];
endmodule
module fir #(parameter T=9, W=12)(input clk, rst, input signed [W-1:0] d, input signed [W-1:0] c[T], output logic signed [2*W+3:0] q, output logic signed [W-1:0] sat);
 logic signed [W-1:0] dl[T]; logic signed [2*W+3:0] acc;
 always_comb begin acc='0; for (int i=0;i<T;i++) acc += dl[i]*c[i]; end
 always_ff @(posedge clk) if (rst) begin dl<='{default:'0}; q<='0; sat<='0; end else begin dl[0]<=d; for(int i=1;i<T;i++) dl[i]<=dl[i-1]; q<=acc; sat <= (q>>>8) > 2047 ? 12'sd2047 : (q>>>8) < -2048 ? -12'sd2048 : W'(q>>>8); end
endmodule
module divider #(W=24)(input clk, rst, go, sgn, input [W-1:0] a, b, output logic [W-1:0] q, r, output logic busy); logic [W-1:0] d; logic [$clog2(W+1)-1:0] n; logic nq, nr; wire [W:0] s={r,q[W-1]}-{1'b0,d};
 always_ff @(posedge clk) if (rst) begin busy<=0; {q,r,d,n,nq,nr}<='0; end else if (go & !busy) begin busy<=1; n<=W; r<=0; nq<=sgn&(a[W-1]^b[W-1])&|b; nr<=sgn&a[W-1]; q<=sgn&a[W-1]?-a:a; d<=sgn&b[W-1]?-b:b; end
  else if (busy) if (n!=0) begin n<=n-1; if (!s[W]) begin r<=s[W-1:0]; q<={q[W-2:0],1'b1}; end else begin r<={r[W-2:0],q[W-1]}; q<={q[W-2:0],1'b0}; end end else begin busy<=0; if (nq) q<=-q; if (nr) r<=-r; end
endmodule
module dsp(input clk, rst, go, sgn, input signed [15:0] x,y,z, input signed [11:0] c[9], output signed [15:0] a,b,e, output signed [27:0] f, output signed [11:0] s, output [23:0] q,r, output busy, output [5:0] cl, output [31:0] sq);
 cordic u(clk,rst,x,y,z,a,b,e); fir v(clk,rst,x[11:0],c,f,s); divider w(clk,rst,go,sgn,{x,y[7:0]},{z,y[15:8]},q,r,busy); assign cl=$clog2({x,y}); assign sq=x*y+(z**2);
endmodule
