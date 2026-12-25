module se_out_same(input clk, input [7:0] a, output logic [7:0] q, r);
  task automatic t(input [7:0] x, output [7:0] y, z); y = x + 1; z = y + 1; endtask
  always_ff @(posedge clk) begin t(a, q, q); r = q; t(r, r, q); end
endmodule
