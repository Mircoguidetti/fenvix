module o1(input clk, input [79:0] a, input [4:0] h, output logic [11:0] y, output logic [15:0] z, output logic [11:0] q);
  typedef struct packed {logic [4:0] h; logic [79:0] v;} s_t; s_t s; assign s = {h, a};
  wire [79:0] v = a;
  assign y = s.v[85:74]; assign z = {4'd0, v[79:68]};
  assign q = v[90:79];
endmodule
