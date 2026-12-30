module i08 (input logic clk, input logic [15:0] i, input logic signed [23:0] a, output logic signed [15:0] z1, z2, z3, z4, z5);
  typedef struct packed {logic [1:0] m; logic signed [9:0] v; logic [3:0] s;} t_t; t_t t; assign t = i; wire signed [9:0] v = i[13:4];
  function automatic signed [15:0] rs(input signed [23:0] a, input [3:0] s); rs = a >>> s; endfunction
  function automatic signed [15:0] id(input signed [23:0] a); id = a; endfunction
  assign z1 = rs(a + t.v, t.s) + $signed(t.v); assign z2 = id(a + t.v); assign z3 = id(a) + $signed(t.v); assign z4 = id(a + v); assign z5 = id(t.v);
endmodule
