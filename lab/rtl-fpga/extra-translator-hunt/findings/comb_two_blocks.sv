// Silent error 2. Two combinational blocks, each writes its own bits of x. The first one
// also reads the bits of the other. When only `hi` changes y must follow it, but in the C++
// of a customer it keeps its old value.
module comb_two_blocks(input logic clk, input logic [99:0] a, input logic [7:0] hi, output logic [7:0] y);
  logic [107:0] x;
  always @* begin
    for (int i = 0; i < 100; i++) x[i] = a[99 - i];
    y = x[107:100];             // always equal to hi
  end
  always @* x[107:100] = hi;
endmodule
