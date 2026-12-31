// reads, 8 rows, 5 columns, column looked at
typedef struct packed { logic v; logic [3:0] tag; } w_t;
module f2d(input logic clk, input logic [2:0] r, c, input w_t [7:0][4:0] t, output logic [3:0] y, output logic v);
  always_ff @(posedge clk) if (c < 5) begin y <= t[r][c].tag; v <= t[r][c].v; end
endmodule
