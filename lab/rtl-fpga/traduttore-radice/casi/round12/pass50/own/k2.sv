// true: p may be less than 0
module k2(input logic clk, input logic [7:0] base, input logic [2:0] off, input logic [7:0] d, input logic we, output logic [39:0][7:0] q);
  int p; assign p = base - off; always_ff @(posedge clk) if (we && p < 40) q[p] <= d;
endmodule
