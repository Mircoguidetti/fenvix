// two clocks: a loop of the C++ that never ends only when the edges of the two clocks come together
module c1(input clk, input ck2, input [63:0] data, input run, output logic [63:0] q, output logic [3:0] w);
  assign w = 0;
  always @(posedge ck2) q <= data;
endmodule
