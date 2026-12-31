// score board: 3 threads, 10 entries, state of 2 bits and a flag
typedef struct packed { logic busy; logic [1:0] st; } e_t;
module f1c(input logic clk, rst, set, clr, input logic [1:0] th, input logic [3:0] n, output e_t [2:0][9:0] sb);
  always_ff @(posedge clk) if (rst) sb <= '0; else begin if (clr) sb[th][n].busy <= 1'b0; if (set) begin sb[th][n].busy <= 1'b1; sb[th][n].st <= 2'd1; end end
endmodule
