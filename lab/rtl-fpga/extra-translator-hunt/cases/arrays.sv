//@ a2d - clk=2
module a2d(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output [7:0] o, output logic [7:0] p);
  logic [7:0] m [0:2][0:4];
  always_ff @(posedge clk) begin m[i][j] <= d; p <= m[k[1:0]][j]; end
  assign o = m[i][k];
endmodule
//@ a3d_mixed - clk=2
module a3d_mixed(input clk, input a, input [1:0] b, input [1:0] c, input [3:0] d, output [3:0] o, output [11:0] row);
  logic [2:0][3:0] m [1:0][3:1];
  always_ff @(posedge clk) if (b != 0 && c != 3) m[a][b][c] <= d;
  assign o = (b != 0 && c != 3) ? m[~a][b][c] : 4'd0; assign row = b != 0 ? m[a][b] : 12'd0;
endmodule
//@ a_offset - clk=2
module a_offset(input clk, input [3:0] i, k, input [7:0] d, output [7:0] o);
  logic [7:0] m [12:5];
  always_ff @(posedge clk) m[i] <= d;
  assign o = m[k];
endmodule
//@ a_neg_range - clk=2
module a_neg_range(input clk, input signed [2:0] i, k, input [7:0] d, output [7:0] o);
  logic [7:0] m [-3:3];
  always_ff @(posedge clk) m[i] <= d;
  assign o = m[k];
endmodule
//@ a_whole_copy - clk=2
module a_whole_copy(input clk, input s, input [1:0] i, input [7:0] d, output [7:0] o);
  logic [7:0] m [0:3], n [3:0];
  always_ff @(posedge clk) begin m[i] <= d; if (s) n <= m; end
  assign o = n[i];
endmodule
//@ a_port - clk=2
module sub_ap(input [7:0] x [0:3], input [1:0] i, output [7:0] y [3:0]); assign y[3] = x[0]; assign y[2] = x[i]; assign y[1] = x[2]; assign y[0] = x[3] ^ x[1]; endmodule
module a_port(input clk, input [7:0] x [0:3], input [1:0] i, output [7:0] y [0:3]); sub_ap u(x, i, y); endmodule
//@ a_port_desc - clk=2
module a_port_desc(input clk, input [7:0] x [3:0], input [1:0] i, output logic [7:0] y [1:4]); always_ff @(posedge clk) begin y[{1'b0,i}+1] <= x[i]; end endmodule
//@ a_port_2d - clk=2
module a_port_2d(input clk, input [3:0] x [0:1][0:2], input i, input [1:0] j, output logic [3:0] y [0:2][0:1], output [3:0] z);
  always_comb for (int a = 0; a < 3; a++) for (int b = 0; b < 2; b++) y[a][b] = x[b][a]; assign z = x[i][j];
endmodule
//@ a_table - clk=2
module a_table(input clk, input [2:0] i, input [1:0] j, output [7:0] a, output [3:0] b, output [7:0] c, output [5:0] e);
  localparam logic [7:0] T [0:5] = '{1, 2, 4, 8, 16, 32}; localparam logic [3:0] U [0:1][0:2] = '{'{1,2,3}, '{4,5,6}};
  localparam logic [7:0] D [0:7] = '{0: 8'hff, 3: 8'h12, default: 8'ha5}; localparam logic [3:0][5:0] P = '{6'd1, 6'd2, 6'd3, 6'd4};
  assign a = T[i]; assign b = U[i[0]][j]; assign c = D[i]; assign e = P[j];
endmodule
//@ a_table_x - clk=2
module a_table_x(input clk, input [1:0] i, output [7:0] a, output [7:0] b);
  localparam logic [7:0] T [0:3] = '{8'h11, 8'bxxxx0001, 8'h33, 8'hzz};
  assign a = T[i]; assign b = T[2] + T[0];
endmodule
//@ a_table_nested_default - clk=2
module a_table_nested_default(input clk, input [1:0] i, input [1:0] j, output [7:0] a, output [7:0] b, output [7:0] c);
  localparam logic [7:0] T [0:3][0:3] = '{default: 8'h3c}; localparam logic [7:0] U [0:3][0:1] = '{1: '{8'd7, 8'd9}, default: '{default: 8'd5}};
  localparam logic [7:0] V [0:3][0:3] = '{2: '{default: 8'h77}, default: 0};
  assign a = T[i][j]; assign b = U[i][j[0]]; assign c = V[i][j];
endmodule
//@ a_table_struct - clk=2
module a_table_struct(input clk, input [1:0] i, output [7:0] a, output [3:0] b);
  typedef struct packed { logic [7:0] a; logic [3:0] b; } t; localparam t T [0:3] = '{'{1, 2}, '{a: 5, b: 6}, '{default: 3}, '{b: 1, default: 0}};
  assign a = T[i].a; assign b = T[i].b;
endmodule
//@ a_table_func - clk=2
module a_table_func(input clk, input [3:0] i, output [7:0] a);
  typedef logic [7:0] t [0:15]; function automatic t mk(); for (int k = 0; k < 16; k++) mk[k] = 8'(k * k + 3); endfunction
  localparam t T = mk(); assign a = T[i];
endmodule
//@ a_table_var_init - clk=2
module a_table_var_init(input clk, input [2:0] i, input we, output [7:0] a);
  logic [7:0] T [0:7] = '{0: 1, 5: 9, default: 8'h40}; always_ff @(posedge clk) if (we) T[i] <= T[i] + 1; assign a = T[i];
endmodule
//@ a_table_var_noinit - clk=2
module a_table_var_noinit(input clk, input [2:0] i, output [7:0] a);
  logic [7:0] T [0:7]; initial for (int k = 0; k < 8; k++) T[k] = 8'(k) ^ 8'h5a; assign a = T[i];
endmodule
//@ a_foreach - clk=2
module a_foreach(input clk, input [3:0][7:0] d, output logic [7:0] s, output logic [3:0] z);
  logic [7:0] m [2:0][1:0];
  always_ff @(posedge clk) foreach (m[i, j]) m[i][j] <= d[i] + 8'(j);
  always_comb begin s = 0; foreach (m[i, j]) s ^= m[i][j]; foreach (d[i]) z[i] = &d[i][3:0]; end
endmodule
//@ a_slice - clk=2
module a_slice(input clk, input [1:0] i, input [7:0] d, output [7:0] o);
  logic [7:0] m [0:7], n [0:3];
  always_ff @(posedge clk) begin m[0:3] <= n; m[4] <= d; n[i] <= d; n[1:2] <= m[4:5]; end
  assign o = m[i] ^ n[i];
endmodule
//@ a_eq - clk=2
module a_eq(input clk, input [1:0] i, input [3:0] d, output e, ne);
  logic [3:0] m [0:3], n [0:3];
  always_ff @(posedge clk) begin m[i] <= d; n[~i] <= d; end
  assign e = m == n; assign ne = m != n;
endmodule
//@ a_index_of_index - clk=2
module a_index_of_index(input clk, input [2:0] i, d, output [2:0] o, p);
  logic [2:0] m [0:7];
  always_ff @(posedge clk) m[m[i]] <= d + m[d]; assign o = m[m[m[i]]]; assign p = m[i][m[d][1:0] == 3 ? 0 : m[d][1:0]];
endmodule
//@ a_packed_multi - clk=2
module a_packed_multi(input clk, input [1:0] i, j, input [3:0] d, output logic [3:0][2:0][3:0] m, output [3:0] o, output [11:0] r, output [7:0] s);
  always_ff @(posedge clk) begin m[i][j == 3 ? 0 : j] <= d; m[~i][1:0] <= {d, ~d}; end
  assign o = m[j][2]; assign r = m[i]; assign s = m[i][2:1];
endmodule
//@ a_packed_asc - clk=2
module a_packed_asc(input clk, input [1:0] i, j, input [3:0] d, output logic [0:3][0:2][3:0] m, output [3:0] o, output [0:7] s);
  always_ff @(posedge clk) begin m[i][j == 3 ? 0 : j] <= d; m[~i][0:1] <= {d, ~d}; end
  assign o = m[j][2]; assign s = m[i][1:2];
endmodule
//@ a_wide_elem - clk=2
module a_wide_elem(input clk, input [1:0] i, j, input [6:0] b, input [99:0] d, output [99:0] o, output [7:0] p);
  logic [99:0] m [0:3];
  always_ff @(posedge clk) begin m[i] <= d; m[j][(b < 90 ? b : 7'd3) +: 9] <= d[8:0]; end
  assign o = m[j]; assign p = m[i][(b < 90 ? b : 7'd0) +: 8];
endmodule
//@ a_oob_npo2 - clk=2
module a_oob_npo2(input clk, input [2:0] i, k, input [15:0] d, output [15:0] o, output [3:0] n);
  logic [15:0] m [0:5];
  always_ff @(posedge clk) begin m[i] <= d; m[k][7:4] <= 4'hf; end
  assign o = m[k]; assign n = m[i][11:8];
endmodule
//@ a_oob_wideidx - clk=2
module a_oob_wideidx(input clk, input [31:0] i, input [39:0] k, input [7:0] d, output [7:0] o, output [7:0] p);
  logic [7:0] m [0:7];
  always_ff @(posedge clk) begin m[i] <= d; end
  assign o = m[k]; assign p = m[i % 9];
endmodule
//@ a_size1 - clk=2
module a_size1(input clk, input i, input [7:0] d, output [7:0] o, output [7:0] p);
  logic [7:0] m [0:0]; logic [7:0] n [0:0][0:1];
  always_ff @(posedge clk) begin m[0] <= d; n[0][i] <= m[0]; end
  assign o = m[i]; assign p = n[0][~i];
endmodule
//@ a_sorted - clk=2
module a_sorted(input clk, input [3:0][7:0] d, output logic [7:0] o [0:3]);
  always_comb begin for (int i = 0; i < 4; i++) o[i] = d[i]; for (int i = 0; i < 3; i++) for (int j = 0; j < 3 - i; j++) if (o[j] > o[j+1]) begin automatic logic [7:0] t = o[j]; o[j] = o[j+1]; o[j+1] = t; end end
endmodule
//@ a_reduce - clk=2
module a_reduce(input clk, input [1:0] i, input [7:0] d, output [7:0] s, x, output [7:0] mx);
  logic [7:0] m [0:3]; always_ff @(posedge clk) m[i] <= d;
  assign s = m.sum(); assign x = m.xor(); assign mx = m.and() | m.or() ^ m.product();
endmodule
