module m1(input clk, input [1:0] a, input [1:0] b, output reg [1:0] q);
  wire [1:0] x [0:1];                       // a table of wires, each bit with its own assign
  genvar i, j;
  generate for (i = 0; i < 2; i = i + 1) begin : row
    for (j = 0; j < 2; j = j + 1) begin : col
      assign x[i][j] = a[i] & b[j];
    end
  end endgenerate
  always @(posedge clk) q <= x[0] ^ x[1];
endmodule
