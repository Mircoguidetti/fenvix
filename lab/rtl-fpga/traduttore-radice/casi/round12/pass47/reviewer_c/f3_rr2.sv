// arbiter in two steps: a port in turn, `(first + i) % P`, and in it a virtual channel in turn
module f3_rr2 #(parameter int P = 5, V = 4) (input logic clk, input logic [2:0] first, input logic [P-1:0][V-1:0] rq, input logic [P-1:0][1:0] rr, output logic [2:0] port, output logic [1:0] vc, output logic v);
  always_comb begin logic [2:0] p; logic [1:0] c;
    port = '0; vc = '0; v = 0;
    for (int i = 0; i < P; i++) begin p = 3'((int'(first) + i) % P);
      for (int k = 0; k < V; k++) begin c = 2'(rr[p] + k); if (!v && rq[p][c]) begin port = p; vc = c; v = 1; end end end end
  logic q; always_ff @(posedge clk) q <= v;
endmodule
