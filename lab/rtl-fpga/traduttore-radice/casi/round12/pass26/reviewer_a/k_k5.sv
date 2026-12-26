module k5(input clk, input rst, input tck, input [7:0] a, output logic [7:0] o, output logic tdo);
  always @(posedge tck) assert (a != 3);
  logic l; always_latch if (tck) l = a[1];
  wire g = tck & l;
  always_ff @(posedge clk or posedge rst) if (rst) o <= 0; else begin o <= o + a; end
  always_ff @(posedge g) tdo <= ~tdo;
endmodule
