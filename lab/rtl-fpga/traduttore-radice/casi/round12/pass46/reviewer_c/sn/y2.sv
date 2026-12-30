// a fixed priority arbiter, and one block that makes the requests and takes the grants back: no loop, r does not depend on g
module arb(input logic [3:0] r, output logic [3:0] g); always_comb for (int i = 0; i < 4; i++) begin g[i] = r[i]; for (int j = 0; j < i; j++) if (r[j]) g[i] = 0; end endmodule
module y2(input clk, input logic [3:0] v, en, output logic [3:0] pop, output logic [3:0] o);
  logic [3:0] rq, gt; always_comb begin rq = v & en; end always_comb begin pop = '0; for (int i = 0; i < 4; i++) if (gt[i]) pop[i] = 1'b1; end
  arb a(.r(rq), .g(gt)); always_ff @(posedge clk) o <= pop;
endmodule
