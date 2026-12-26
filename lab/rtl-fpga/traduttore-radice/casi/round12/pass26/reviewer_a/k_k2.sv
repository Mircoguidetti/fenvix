module k2(input clk, input en, input [7:0] a, output logic [7:0] o, output e);
  always_ff @(posedge en) $display("x");
  always_ff @(posedge clk) if (en) o <= o + a;
  assign e = en & a[0];
endmodule
