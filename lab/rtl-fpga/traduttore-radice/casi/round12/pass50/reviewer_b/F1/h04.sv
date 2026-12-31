typedef struct packed { logic [1:0] st; logic [2:0] cnt; } s_t; typedef struct packed { s_t [7:0] e; } b_t;
module h04(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [2:0] c, output b_t [2:0] t);
  always_ff @(posedge clk) t[r].e[j].cnt <= c;
endmodule
