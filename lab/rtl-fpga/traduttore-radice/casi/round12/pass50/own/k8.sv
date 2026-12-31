// true: the wrap of the multiplication
module k8(input logic clk, input logic [31:0] base, input logic [7:0] d, input logic we, output logic [31:0][7:0] q);
  logic [31:0] p; assign p = base & 32'h2000001f; always_ff @(posedge clk) if (we) q[p] <= d;
endmodule
