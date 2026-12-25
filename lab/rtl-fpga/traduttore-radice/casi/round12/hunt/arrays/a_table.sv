module a_table(input clk, input [2:0] i, input [1:0] j, output [7:0] a, output [3:0] b, output [7:0] c, output [5:0] e);
  localparam logic [7:0] T [0:5] = '{1, 2, 4, 8, 16, 32}; localparam logic [3:0] U [0:1][0:2] = '{'{1,2,3}, '{4,5,6}};
  localparam logic [7:0] D [0:7] = '{0: 8'hff, 3: 8'h12, default: 8'ha5}; localparam logic [3:0][5:0] P = '{6'd1, 6'd2, 6'd3, 6'd4};
  assign a = T[i]; assign b = U[i[0]][j]; assign c = D[i]; assign e = P[j];
endmodule
