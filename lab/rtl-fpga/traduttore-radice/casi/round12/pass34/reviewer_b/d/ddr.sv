module t(input logic clk, input logic [3:0] d, input logic en, output logic [7:0] w, output logic [3:0] o, output logic [3:0] e, output logic [3:0] f);
 logic [3:0] p, n; always_ff @(posedge clk) p <= d; always_ff @(negedge clk) n <= d; always_ff @(posedge clk) w <= {n,p}; assign o = clk ? p : n; always_ff @(edge clk) e <= e + d; always_ff @(posedge clk iff en) f <= f ^ d;
endmodule
