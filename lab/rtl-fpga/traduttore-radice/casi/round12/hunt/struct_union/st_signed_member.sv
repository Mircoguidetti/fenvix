module st_signed_member(input clk, input [15:0] d, output logic [15:0] o, output lt, output logic signed [15:0] m);
  typedef struct packed signed { logic signed [7:0] a; logic [7:0] b; } t; t s;
  always_ff @(posedge clk) s <= d;
  assign o = s >>> 3; assign lt = s < 0; assign m = s.a * $signed(s.b);
endmodule
