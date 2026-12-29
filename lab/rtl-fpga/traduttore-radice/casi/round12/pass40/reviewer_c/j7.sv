// statistics table: a ratio (two inputs of the divider tied together by the integrator) and the total, written only once every 2^24 ticks
module j7 (input logic clk, rst_n, input logic [6:0] a, input logic [7:0] n, x, y, output logic [15:0] q);
  logic [15:0] mem [128]; logic [23:0] t;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) t <= '0; else t <= t + 1;
  always_ff @(posedge clk) begin if (t == 24'hfffff0) mem[a] <= {n / n, x + y}; q <= mem[a]; end
endmodule
