typedef struct packed { logic [4:0][3:0] x; } s_t;
module r05(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [3:0] d, output s_t [2:0] t);
  always_ff @(posedge clk) if (j < 5) t[r].x[j] <= d;
endmodule
