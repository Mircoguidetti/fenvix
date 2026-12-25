interface bif; logic [3:0] d; logic r; endinterface
module k3s(bif b); assign b.r = 1'b1; endmodule
module k3(input clk, input [3:0] a, output logic [3:0] q);
  bif b(); bif c(); k3s u(b); k3s v(c); assign b.d = 4'd3; assign c.d = a;
  always_ff @(posedge clk) if (b.r & c.r) q <= b.d ^ c.d;
endmodule
