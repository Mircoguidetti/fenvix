module a_table_x(input clk, input [1:0] i, output [7:0] a, output [7:0] b);
  localparam logic [7:0] T [0:3] = '{8'h11, 8'bxxxx0001, 8'h33, 8'hzz};
  assign a = T[i]; assign b = T[2] + T[0];
endmodule
