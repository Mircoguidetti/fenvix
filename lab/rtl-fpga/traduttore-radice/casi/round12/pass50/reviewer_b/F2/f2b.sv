// loop over the ways, a constant number: only the set changes, 8 sets of 8
typedef struct packed { logic v; logic [3:0] tag; } w_t;
module f2b(input logic clk, fill, input logic [2:0] set, input logic [2:0] hit, input logic [3:0] tag, output w_t [7:0][2:0] t);
  always_ff @(posedge clk) for (int w = 0; w < 3; w++) if (fill && hit[w]) begin t[set][w].v <= 1'b1; t[set][w].tag <= tag; end
endmodule
