typedef struct packed { logic [1:0] st; logic [2:0] cnt; } s_t;
module h03(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [2:0] c, output s_t [2:0][7:0] t);
  always_ff @(posedge clk) t[r][j].cnt <= c;
endmodule
