//TOP top
typedef struct packed {logic [1:0] hi; logic [2:0] lo;} e_t;
module top(input clk, rst, input [1:0] r, input [1:0] a, output logic [14:0] y);
  e_t [2:0] v;
  always @(posedge clk) if (rst) v <= '0; else v[r].hi <= a;
  assign y = v;
endmodule
