module r4(input logic clk, rst_n, input logic [3:0] a, output logic [3:0] g, output logic [15:0] c); // clock divided and gated, async reset synchronised
  logic [1:0] rs; logic r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) rs <= 0; else rs <= {rs[0], 1'b1}; assign r = rs[1]; logic en; always_latch if (!clk) en <= a[0]; wire ck = clk & en;
  always_ff @(posedge ck or negedge r) if (!r) c <= 0; else c <= c + 1; always_ff @(negedge clk or negedge r) if (!r) g <= '0; else g <= g ^ {c[0], a[3:1]}; endmodule
