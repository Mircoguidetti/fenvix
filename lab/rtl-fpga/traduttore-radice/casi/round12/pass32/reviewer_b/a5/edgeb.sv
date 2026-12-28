module edgeb(input clk, input d, r, output logic q, output logic [1:0] n); always_ff @(edge clk) q<=d; always @(posedge clk, posedge r) if(r) n<=0; else n<=n+q; endmodule
