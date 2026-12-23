interface ii; logic [3:0] d; logic v; endinterface
module q(input logic clk, input logic we, input logic [3:0] x, output logic [3:0] o0);
  ii b();
  always_ff @(posedge clk) if (we) b.d <= 4'd5;
  assign b.v = we; assign o0 = b.d ^ {4{b.v}};
endmodule
