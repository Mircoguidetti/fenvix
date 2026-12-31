typedef struct packed { logic v; logic [2:0] c; } e_t;
module r01(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic d, output e_t [2:0][4:0] t);
  always_ff @(posedge clk) if (j < 5) t[r][j].v <= d;
endmodule
