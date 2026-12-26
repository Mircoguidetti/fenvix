// `&` and `|` as conditions of one bit; the old value is needed only in a corner
module s6(input a,b,c,d, input [2:0] s, output logic p, q, output logic [2:0] r);
 always_latch begin if(a) p=b; if(c) p=p&d; end
 always_latch begin if(a|b) q=c; else if(c&~d) q=1'b0; if (q & a) r = s; end
endmodule
