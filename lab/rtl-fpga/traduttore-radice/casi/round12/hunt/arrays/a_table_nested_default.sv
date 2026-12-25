module a_table_nested_default(input clk, input [1:0] i, input [1:0] j, output [7:0] a, output [7:0] b, output [7:0] c);
  localparam logic [7:0] T [0:3][0:3] = '{default: 8'h3c}; localparam logic [7:0] U [0:3][0:1] = '{1: '{8'd7, 8'd9}, default: '{default: 8'd5}};
  localparam logic [7:0] V [0:3][0:3] = '{2: '{default: 8'h77}, default: 0};
  assign a = T[i][j]; assign b = U[i][j[0]]; assign c = V[i][j];
endmodule
