// the same with a structure in each place, 12 bits
typedef struct packed { logic v; logic [2:0] c; logic [7:0] d; } e_t;
module v2(input logic clk, input logic pg, input logic [5:0] base, off, input e_t d, input logic we, output logic [239:0] q);
  e_t [19:0] m [2]; int p; assign p = base + off;
  always_ff @(posedge clk) begin if (we && p < 20) m[pg][p] <= d; q <= m[~pg]; end
endmodule
