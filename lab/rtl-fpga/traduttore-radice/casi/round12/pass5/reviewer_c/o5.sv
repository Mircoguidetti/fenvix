module o5(input ca, input [7:0] d, output logic [7:0] a, b);
  // glitch seen by different signals: m and its opposite as another wire
  logic dv, x;
  always @(posedge ca) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x; wire nm; assign nm = !m && 1'b1;
  always @(posedge m) a <= a + d;
  always @(posedge nm) b <= a;
endmodule
