typedef struct packed { logic [1:0] a; logic [2:0] c; } e_t;
module h06(input logic clk, input logic [1:0] r, input logic [1:0] a, input logic [2:0] c, output e_t [2:0] t);
  always_ff @(posedge clk) begin t[r].a <= a; t[r].c <= c; end
endmodule
