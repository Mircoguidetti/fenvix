module k6(input logic clk, input logic [7:0] base, input logic [7:0] d, input logic we, output logic [44:0] q);
  int p; assign p = base + 3; always_ff @(posedge clk) if (we && p < 39) q[p +: 8] <= d;
endmodule
