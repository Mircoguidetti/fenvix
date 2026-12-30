// array slices whose place changes, arrays of wide rows moved by whole, equality of slices
module s03(input logic clk, input logic [95:0] d, input logic e, input logic [1:0] k, output logic [95:0] y, output logic o);
  logic [95:0] a [4], b [4]; logic [95:0] g [2][4];
  always_ff @(posedge clk) begin if (e) begin a[1:3] = a[0:2]; a[0] = d; end b <= a; g[k[0]] = b; g[1] = g[0]; g[0][1:2] = g[1][0:1]; end
  assign y = g[e][k] ^ b[k], o = a[0:1] == b[2:3];
endmodule
