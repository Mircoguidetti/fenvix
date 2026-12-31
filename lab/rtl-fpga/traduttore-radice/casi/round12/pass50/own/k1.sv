// true: base + off may be past 40, no test
module k1(input logic clk, input logic [7:0] base, input logic [2:0] off, input logic [7:0] d, input logic we, output logic [39:0][7:0] q);
  int p; assign p = base + off; always_ff @(posedge clk) if (we && p < 41) q[p] <= d;
endmodule
