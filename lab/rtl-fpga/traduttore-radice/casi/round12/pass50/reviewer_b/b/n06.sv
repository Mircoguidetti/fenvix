// struct field with index in middle
typedef struct packed { logic v; logic [2:0] c; } e_t;
module n06(input logic clk, rst_n, input logic [1:0] r, input logic [2:0] j, input logic d, input logic [2:0] cc, output e_t [2:0][4:0] t, output logic o);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) t <= '0; else begin t[r][j].v <= d; t[r][j].c <= cc; end
  assign o = t[r][j].c[1];
endmodule
