typedef struct packed { logic [1:0] a; logic [2:0] c; } e_t;
module h07(input logic clk, input logic [1:0] r, input logic i, input logic a, input logic [2:0] c, output e_t [2:0] t);
  always_ff @(posedge clk) begin t[r].a[i] <= a; t[r].c <= c; end
endmodule
