module k3 #(parameter string MODE="FAST", parameter real R=1.5, parameter int N=8, localparam int M=int'(R*N), parameter bit [N-1:0] INIT='h5a)(input clk, input [N-1:0] x, output logic [M-1:0] y, output logic [N-1:0] z, output logic [3:0] w, output logic [7:0] k);
 localparam int T[4]='{1,3,5,7}; function automatic int g(int n); return n<2?n:g(n-1)+g(n-2); endfunction localparam int F=g(10); logic [N-1:0] s=INIT;
 always_ff @(posedge clk) begin s<=x^s; if (MODE=="FAST") y<={x,s[N-1-:M-N]}; else y<='0; end always_comb begin int i; i=0; w=0; do begin w+=4'(x[i])*4'(T[i]); i++; end while(i<4); z=s; repeat(3) z={z[0],z[$left(z):1]}; end
 always_comb begin : srch k=0; for (int i=0;i<$size(x);i++) begin : lp if (!x[i]) disable lp; k=k+8'(F+i); if (k>200) disable srch; end end
endmodule
