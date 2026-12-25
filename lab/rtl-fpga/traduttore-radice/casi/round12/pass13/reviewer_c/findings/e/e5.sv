module e5(input ck, input ck2, input [7:0] a, output logic [7:0] y, z, output o);
  logic d = 0; always_ff @(posedge ck) d <= ~d; wire g = d; initial begin z = 1; z <= 2; end
  always_ff @(posedge g) y <= y + a; always_ff @(posedge ck2) z <= z ^ y; assign o = g;
endmodule
