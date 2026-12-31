// one of the two copies is right
module leaf #(parameter N=40)(input logic clk, input logic [7:0] base, input logic [2:0] off, input logic [7:0] d, input logic we, output logic [39:0][7:0] q);
  int p; assign p = base + off; always_ff @(posedge clk) if (we && p < N) q[p] <= d;
endmodule
module k3(input logic clk, input logic [7:0] base, input logic [2:0] off, input logic [7:0] d, input logic we, output logic [39:0][7:0] q, r);
  leaf #(40) a(.*); leaf #(44) b(.q(r), .*);
endmodule
