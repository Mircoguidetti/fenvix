module concat_swap(input clk, input ld, input [7:0] a, b, output logic [7:0] x, y);
  always_ff @(posedge clk) if (ld) {x, y} = {a, b}; else {x[3:0], y, x[7:4]} = {y, x};
endmodule
