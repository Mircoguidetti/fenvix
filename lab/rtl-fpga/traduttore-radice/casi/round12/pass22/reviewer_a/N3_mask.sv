// The mask of the lanes that a burst of LEN words starting at FIRST uses: what falls past the last lane is lost
module lanes #(parameter int FIRST = 0, LEN = 1)(input clk, input [7:0] d, output logic [7:0] q);
  function automatic logic [7:0] mask();
    mask = 0;
    for (int i = 0; i < LEN; i++) mask[FIRST + i] = 1'b1;
  endfunction
  localparam logic [7:0] MASK = mask();
  always_ff @(posedge clk) q <= d & MASK;
endmodule
module t(input clk, input [7:0] d, output [7:0] q);
  lanes #(.FIRST(6), .LEN(4)) u(clk, d, q);      // MASK: c0
endmodule
