typedef struct packed { logic v; logic d; } l_t;
module g07(input logic clk, input logic [2:0] s, input logic [1:0] w, input logic d, output l_t [7:0][2:0] t);
  always_ff @(posedge clk) if (w < 3) t[s][w].v <= d;
endmodule
