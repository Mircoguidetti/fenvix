module k3(input clk, input tck, input [7:0] a, output logic [7:0] o, output tdo);
  logic unused; always_ff @(posedge tck) unused <= a[0];
  logic l; always_latch if (!tck) l = a[1];
  assign tdo = l & tck;
  always_ff @(posedge clk) o <= o + a;
endmodule
