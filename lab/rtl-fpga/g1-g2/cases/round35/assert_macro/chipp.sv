`include "asrt.vh"
module chip_a(input logic clk, output logic [7:0] q);
  always_ff @(posedge clk) begin

    q <= q + 8'd1;
  end
  `PCHECK(`MAXV > 8'd3, "maxv")
endmodule
