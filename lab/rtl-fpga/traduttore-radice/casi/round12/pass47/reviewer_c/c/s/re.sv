module re (input logic clk, input logic [2:0] ro, input logic [4:0][3:0] rq, input logic [4:0][1:0] rr, input logic [1:0] r0, output logic v);
  always_comb begin logic [2:0] pp; logic [1:0] vv; pp = 3'((int'(ro) + 1) % 5); vv = 2'(rr[pp] + 1); v = rq[pp][vv]; end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
