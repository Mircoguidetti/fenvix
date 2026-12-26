module s4(input clk, input [2:0] n, input [70:0] a, output logic [79:0] o [6]);
  typedef struct packed {logic [30:0] h; logic [39:0] l;} s_t; s_t v; assign v = a; wire [6:0] z = 68; wire [6:0] y = 0;
  assign o[0] = v[z +: 8]; assign o[1] = v[75:60]; assign o[2] = v[72] + z; assign o[3] = v[127:40]; assign o[4] = v[z +: 40] + y; assign o[5] = v[79:71] * z;
endmodule
