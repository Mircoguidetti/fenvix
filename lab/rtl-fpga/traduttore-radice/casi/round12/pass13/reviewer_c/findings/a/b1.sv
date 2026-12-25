typedef struct packed {logic v; logic [3:0] idx;} pk;
module b1(input clk, input pk p, input [7:0] d, input [3:0] ra, output [7:0] q);
  logic [7:0] m [16];
  always_ff @(posedge clk) if (p.v) m[p.idx] <= d;
  assign q = m[ra];
endmodule
