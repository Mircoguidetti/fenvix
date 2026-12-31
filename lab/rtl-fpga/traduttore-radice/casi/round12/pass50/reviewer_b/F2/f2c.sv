// two loops: no index changes
typedef struct packed { logic v; logic [3:0] tag; } w_t;
module f2c(input logic clk, input logic [5:0][2:0] hit, input logic [3:0] tag, output w_t [5:0][2:0] t);
  always_ff @(posedge clk) for (int s = 0; s < 6; s++) for (int w = 0; w < 3; w++) if (hit[s][w]) begin t[s][w].v <= 1'b1; t[s][w].tag <= tag; end
endmodule
