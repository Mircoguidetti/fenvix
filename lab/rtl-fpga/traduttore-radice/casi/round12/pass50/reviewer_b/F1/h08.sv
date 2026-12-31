typedef struct packed { logic [1:0] a; logic [2:0] c; } e_t;
module h08(input logic clk, input logic [1:0] r, input logic [1:0] a, input logic [2:0] c, output e_t [2:0] o);
  e_t [2:0] t; assign o = t; always_ff @(posedge clk) if (r < 3) begin t[r].a <= a; t[r].c <= c; end
endmodule
