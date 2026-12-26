// partly written then read, with cases that look full and are not
module s1(input clk, input [1:0] s, input [2:0] t, input a, b, input [7:0] d, output logic [7:0] y, z, output logic p, q);
 logic [7:0] v, w; logic f, g;
 always_comb begin case(s) 0: v=d; 1: v=~d; 2: v=d+1; 3: v=d-1; endcase y=v; if(a) v=v^8'h55; z=v; end
 always_comb begin if(a) f=b; else if(!a) f=s[0]; p=f; f=f^t[0]; q=f&b; end
endmodule
