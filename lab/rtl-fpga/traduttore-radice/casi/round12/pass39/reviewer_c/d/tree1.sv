// adder tree w/ generate heap in packed array, csa 4:2, signed ext, pipeline per level (mixed: leaves wires, nodes regs)
module tree1 #(parameter N=16,W=16)(input clk, input signed [N-1:0][W-1:0] x, input [N-1:0] en, output logic signed [W+3:0] s, output logic [W+3:0] c);
 logic signed [W+3:0] t [1:2*N-1];
 for (genvar i=0;i<N;i++) assign t[N+i] = en[i] ? $signed(x[i]) : '0;
 for (genvar i=1;i<N;i++) always_ff @(posedge clk) t[i] <= t[2*i]+t[2*i+1];
 assign s=t[1];
 logic [W+3:0] a,b; always_comb begin a=0;b=0; for (int i=0;i<N;i++) begin automatic logic [W+3:0] z=(W+4)'($signed(x[i])), n=a^b^z; b=((a&b)|(a&z)|(b&z))<<1; a=n; end end
 always_ff @(posedge clk) c<=a+b;
endmodule
