module rp1 #(parameter int P = 5) (input logic clk, input logic [2:0] ro, input logic [P-1:0] rq, output logic [2:0] w, output logic v);
  always_comb begin logic [2:0] pp; w = '0; v = 0; for (int i = 0; i < P; i++) begin pp = 3'((int'(ro) + i) % P); if (!v && rq[pp]) begin w = pp; v = 1; end end end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
