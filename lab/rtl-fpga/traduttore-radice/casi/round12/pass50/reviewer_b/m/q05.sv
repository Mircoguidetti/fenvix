module q05(input logic clk, rst_n, input logic s, output logic o);
  enum {A, B, C} st, nx; always_ff @(posedge clk, negedge rst_n) if (!rst_n) st <= A; else st <= nx; always_comb begin nx = st; case (1'b1) st == A: if (s) nx = B; st == B: nx = s ? C : A; default: if (!s) nx = nx.first(); endcase end assign o = st == C;
endmodule
