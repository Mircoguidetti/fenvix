module rd (input logic clk, input logic [2:0] ro, input logic [4:0][3:0] rq, input logic [4:0][1:0] rr, input logic [1:0] r0, output logic v);
  always_comb begin logic [2:0] pp; logic [1:0] vv; v = 0; pp = 3'((int'(ro) + 1) % 5); for (int k = 0; k < 4; k++) begin vv = 2'(r0 + k); if (rq[pp][vv]) v = 1; end end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
