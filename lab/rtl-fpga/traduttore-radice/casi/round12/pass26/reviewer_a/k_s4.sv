module s4(input clk, tck, input [7:0] a, output logic [7:0] m, o, output logic r);
  always_latch if (tck) m = a;
  always_ff @(posedge clk) o <= m; 
  always_ff @(posedge clk) r <= tck;
endmodule
