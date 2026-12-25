//C clk=2
module case_32003434(input clk, input x, y, z, input [1:0] i2, input [1:0] d, e, output [3:0] o);
  logic [1:0] r1; always @(negedge clk) r1 <= ((z & x) ? d : e);
  logic b2; always @(posedge clk) b2 <= y;
  logic [1:0] m3 [0:2]; logic [1:0] t5; always @* begin if (b2) m3[0][0] = r1[1]; m3[1] = e; end wire [1:0] q4 = m3[{y,z}] ^ t5;
  assign o = {r1, q4};
endmodule
