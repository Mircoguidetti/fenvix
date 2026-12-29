module n3(input signed [5:0] i, input [15:0] d, input c, output logic [3:0] y);
 logic [19:4] v;  assign v=d;
 always_comb begin y=0; if (i==5 || c) y=v[i +: 4]; end
endmodule
