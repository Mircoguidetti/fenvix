module j9(input clk, input d, output logic q, output logic [2:0] n); wire w=1'b1; logic r=w; initial begin n=0; if(w) n=3; end always_ff @(posedge clk) begin q<=r^d; r<=q; n<=n+q; end endmodule
