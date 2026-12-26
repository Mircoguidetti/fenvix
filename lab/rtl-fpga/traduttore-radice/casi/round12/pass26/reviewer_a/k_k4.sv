module k4(input clk, input tck, input [7:0] a, output logic [7:0] o, output logic tdo);
  logic [3:0] z; always_ff @(posedge tck) z <= z;
  logic l; always_latch if (tck) l = a[1];
  always_ff @(posedge clk) begin o <= o + a; tdo <= l; end
endmodule
