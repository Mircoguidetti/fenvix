module k13 #(parameter N=1024)(input clk, input [N-1:0] v, input [9:0] p, output logic [9:0] i0, output logic f, output logic [N-1:0] m);
 always_comb begin i0 = 0; f = 0; m = v; for (int i=0;i<N;i++) begin if (!f && m[i] && i >= p) begin f = 1; i0 = 10'(i); m[i] = 0; end end end
endmodule
