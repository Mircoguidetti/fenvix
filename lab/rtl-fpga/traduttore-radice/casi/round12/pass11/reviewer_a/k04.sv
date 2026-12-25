module k04 #(parameter N=256)(input clk, input [N-1:0] req, input [7:0] ptr, output logic [N-1:0] gnt, output logic [7:0] id, output logic any);
 always_comb begin gnt = '0; id = '0; any = 0;
  for (int i=0;i<N;i++) begin automatic logic [7:0] k; k = 8'(ptr + i); if (!any && req[k]) begin gnt[k] = 1; id = k; any = 1; end end end
endmodule
