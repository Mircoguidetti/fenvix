typedef struct packed {logic v; logic [3:0] idx;} pk;
module a3(input clk, input pk p, input [7:0] d, input [3:0] ra, input [7:0] cnt, output [7:0] q, q2);
  logic [7:0] m [16], n[16];
  always_ff @(posedge clk) begin if (p.v) m[p.idx] <= d; n[4'(cnt)] <= d; end
  assign q = m[ra]; assign q2 = n[ra];
endmodule
