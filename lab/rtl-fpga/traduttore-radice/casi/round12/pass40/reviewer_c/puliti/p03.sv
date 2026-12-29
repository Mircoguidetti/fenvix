module p03 (input logic clk, rst_n, input logic [7:0] d, output logic co, output logic [1:0] cc, output logic [7:0] q);
  assign co = clk; assign cc = {clk, ~clk};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= d;
endmodule
