module lets(input clk, input [3:0] a,b, output logic [7:0] y, output logic o); let mx(x,y=4'd3)= x>y?x:y; let p(q)=^q; always_ff @(posedge clk) begin y<=mx(a,b)*mx(b); o<=p(a+b); end endmodule
