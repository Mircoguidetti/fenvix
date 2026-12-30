module h5 #(parameter N=32)(input clk, input [N-1:0] a, b, output logic [2*N-1:0] y);
 logic [2*N-1:0] pp [N]; logic [2*N-1:0] s, c, t;
 always_comb begin for (int i=0;i<N;i++) pp[i] = b[i] ? {{N{1'b0}},a} << i : '0; s='0; c='0; for (int i=0;i<N;i++) begin t = s ^ c ^ pp[i]; c = ((s&c)|(s&pp[i])|(c&pp[i]))<<1; s = t; end end
 always_ff @(posedge clk) y<=s+c;
endmodule
