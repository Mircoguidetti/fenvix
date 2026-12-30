module rp2 #(parameter int P = 5) (input logic clk, input logic [2:0] ro, input logic [P-1:0][3:0] rq, input logic [P-1:0][1:0] rr, output logic [2:0] w, output logic v);
  always_comb begin logic [2:0] pp; logic [1:0] vv; w = '0; v = 0; for (int i = 0; i < P; i++) begin pp = 3'((int'(ro) + i) % P); for (int k = 0; k < 4; k++) begin vv = 2'(rr[pp] + k); if (!v && rq[pp][vv]) begin w = pp; v = 1; end end end end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
