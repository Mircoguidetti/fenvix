module q10(input logic clk, input logic [7:0] a, b, output logic [7:0] y, output logic c);
  always_ff @(posedge clk) begin : blk logic [8:0] t; t = a + b; {c, y} <= t; if (t[8]) y <= '1; end
endmodule
