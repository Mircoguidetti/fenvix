module gclkmux(input logic clk, clk2, rst_n, sel, input logic [7:0] d, output logic [7:0] q, output logic gck);
  logic [1:0] a, b; always_ff @(negedge clk or negedge rst_n) if (!rst_n) a <= 0; else a <= {a[0], ~sel & ~b[1]};
  always_ff @(negedge clk2 or negedge rst_n) if (!rst_n) b <= 0; else b <= {b[0], sel & ~a[1]};
  assign gck = (clk & a[1]) | (clk2 & b[1]); always_ff @(posedge gck or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d;
endmodule
