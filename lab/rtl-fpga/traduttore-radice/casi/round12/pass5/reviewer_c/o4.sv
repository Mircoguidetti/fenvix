module o4(input ca, input [7:0] d, output logic [7:0] a, b, output logic [1:0] c);
  // two phases from a counter written with =
  wire p0 = c == 1, p1 = c != 1;
  always @(posedge ca) begin c = c + 1; end
  always @(posedge p0) a <= a + d;
  always @(posedge p1) b <= a;
endmodule
