module M1b(input clk, input [1:0] i, j, input we, clr, input [7:0] d, e, output [7:0] q0, q1);
  reg [7:0] m [0:1];
  always @(posedge clk) if (we) m[i[0]] <= d;
  always @(posedge clk) m[j[0]] <= e;
  always @(negedge clk) if (clr) for (int k = 0; k < 2; k++) m[k] <= 8'h0;
  assign q0 = m[0]; assign q1 = m[1];
endmodule
