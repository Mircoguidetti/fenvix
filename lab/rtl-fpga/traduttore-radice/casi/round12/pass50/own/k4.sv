// a loop: only the last round is past the end
module k4(input logic clk, input logic [7:0] base, input logic [3:0][7:0] d, input logic we, output logic [39:0][7:0] q);
  int p; assign p = base + 0; always_ff @(posedge clk) if (we && p < 37) for (int i = 0; i < 4; i++) q[p + i] <= d[i];
endmodule
