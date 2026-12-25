module undriven_bits(input clk, input [3:0] a, output [7:0] y, output logic [7:0] r);
  assign y[5:2] = a; always_ff @(posedge clk) r[6:3] <= a;
endmodule
