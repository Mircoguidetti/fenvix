module o2(input clk, input [39:0] a, input [4:0] h, output logic [11:0] y, output logic [15:0] z, output logic [11:0] q);
  typedef struct packed {logic [4:0] h; logic [39:0] v;} s_t; s_t s; assign s = {h, a};
  wire [39:0] v = a;
  assign y = s.v[45:34]; assign z = {4'd0, v[39:28]};
  assign q = v[50:39];
endmodule
