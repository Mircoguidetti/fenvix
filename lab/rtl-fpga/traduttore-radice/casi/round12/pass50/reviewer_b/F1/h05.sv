typedef struct packed { logic [1:0] st; logic [2:0] cnt; } s_t;
module h05(input logic clk, input logic [2:0] j, input logic [1:0] r, input logic [2:0] c, output s_t [5:0] t);
  always_ff @(posedge clk) t[j].cnt[r] <= c[0];
endmodule
