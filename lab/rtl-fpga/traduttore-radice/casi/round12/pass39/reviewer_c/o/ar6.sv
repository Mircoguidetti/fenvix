module ar6 #(parameter N=6)(input clk, rst, input [N-1:0] r, output logic [N-1:0] g); localparam LW=N>1?$clog2(N):1; logic [LW-1:0] p;
 always_comb begin g='0; for (int i=0;i<N;i++) if (g=='0 && r[(int'(p)+i)%N])
   g[(int'(p)+i)%N]=1'b1; end
 always_ff @(posedge clk) if (rst) p<='0; else if (|g) for (int i=0;i<N;i++) if (g[i]) p<=LW'((i+1)%N);
endmodule
