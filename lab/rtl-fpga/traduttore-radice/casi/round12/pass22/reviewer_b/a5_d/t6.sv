module leaf(input clk, input [3:0] a, output logic [3:0] q); parameter N=1; logic [3:0] p [N]; always_ff @(posedge clk) begin p[0]<=a; for (int i=1;i<N;i++) p[i]<=p[i-1]; end assign q=p[N-1]; endmodule
module t(input clk, input [7:0] a, output [7:0] y,y1); 
for (genvar i=0;i<2;i++) begin : g leaf #(.N(i+1)) l(.clk,.a(a[4*i+:4]),.q(y[4*i+:4])); end assign y1={g[0].l.p[0],g[1].l.p[1]}; endmodule
