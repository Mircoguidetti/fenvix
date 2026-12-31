typedef struct packed { logic v; logic d; } l_t;
module g05(input logic clk, input logic [2:0] s, input logic [2:0] w, input logic d, output l_t [4:0][5:0] t);
  always_ff @(posedge clk) if (w < 6) t[s][w].v <= d;
endmodule
