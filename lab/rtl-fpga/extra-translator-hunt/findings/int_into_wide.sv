// Silent error 3. A 32-bit difference of two small memory elements replaces one field of a
// packet of 96 bits. The 32 bits are right, but Verilator also sets to 1 the bits of the
// field next to them.
module int_into_wide(input logic clk, input logic i, input logic [7:0] a, input logic [95:0] in, output logic [95:0] q);
  logic [7:0] m [0:1];
  always_ff @(posedge clk) begin
    m[i] <= a;
    q <= in;                     // tag 48 bits, length 32 bits, id 16 bits
    q[47:16] <= m[0] - m[1];     // the length
  end
endmodule
