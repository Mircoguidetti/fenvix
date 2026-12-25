module a_table_struct(input clk, input [1:0] i, output [7:0] a, output [3:0] b);
  typedef struct packed { logic [7:0] a; logic [3:0] b; } t; localparam t T [0:3] = '{'{1, 2}, '{a: 5, b: 6}, '{default: 3}, '{b: 1, default: 0}};
  assign a = T[i].a; assign b = T[i].b;
endmodule
