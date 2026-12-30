// slices of the same array that overlap, with =
module s01(input logic clk, input logic [7:0] d, input logic [1:0] w, output logic [31:0] y, z, u);
  logic [7:0] a [0:3], b [0:3], c [0:3];
  always_ff @(posedge clk) begin a[1:3] = a[0:2]; a[0] = d; end
  always_ff @(posedge clk) begin if (w == 1) b = '{b[3], b[0], b[1], b[2]}; else if (w == 2) b[0:2] = b[1:3]; else if (w == 0) b[w] = d; end
  always_comb begin c = '{d, d + 8'd1, d + 8'd2, d + 8'd3}; if (w[0]) c[1:3] = c[0:2]; if (w[1]) c = '{c[1], c[0], c[3], c[2]}; end
  assign y = {a[0], a[1], a[2], a[3]}, z = {b[0], b[1], b[2], b[3]}, u = {c[0], c[1], c[2], c[3]};
endmodule
