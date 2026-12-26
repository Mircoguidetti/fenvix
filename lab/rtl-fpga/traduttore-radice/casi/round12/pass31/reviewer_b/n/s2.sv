// 1 bit latches written through and/or
module s2(input clk, input a,b,c, input [1:0] s, output logic p,q,r, output logic l1,l2);
 always_latch begin if(a&b) l1=c; end
 always_latch begin if(a) l2=b; else if(b) l2=c&l1; end
 logic f; always_comb begin case({a,b}) 0: f=c; 1: f=1; 2: f=0; 3: f=~c; endcase p=f; if(f) begin case(s) 0,1: f=a; 2: f=b; 3: f=c; endcase end q=f; end
 always_ff @(posedge clk) begin logic h; if(a) h=b; else h=c; if(h) begin h=h&s[0]; r<=h; end else r<=r|h; end
endmodule
