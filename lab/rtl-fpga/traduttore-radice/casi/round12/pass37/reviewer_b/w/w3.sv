module w3(input ca,cb,input en,input [7:0] d,output logic [7:0] x,y,z,output logic [7:0] l);
 always_latch if(ca) l=d^y; always_ff @(posedge cb) x<=l; always_ff @(negedge ca) y<=x+1; logic e; always_latch if(!cb) e=en^x[0]; wire g=cb&e; always_ff @(posedge g) z<=l+y;
endmodule
