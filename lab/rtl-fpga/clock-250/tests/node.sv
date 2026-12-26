// Every node of a grid, the one of today (old_nodo: the same file with another name) and the new one, on the same wires. `bad` counts the cycles where one output differs.
module node #(parameter int NX = 8, parameter int NY = 8) (
  input logic clk, attivo, input logic [2:0] v, input logic [10:0] l_dst, ix_dst, iy_dst, input logic [23:0] l, ix, iy, output logic bad, output logic [2:0] arrived
);
  logic [NX*NY-1:0] differs, a, x, y;
  for (genvar i = 0; i < NX * NY; i++) begin : g
    logic [101:0] o [2];
    old_nodo #(.NX(NX), .X(i % NX), .Y(i / NX)) u_old (.clk, .attivo, .l_v(v[0]), .l_dst, .l_rd(l[23:16]), .l_val(l[15:0]), .ix_v(v[1]), .ix_dst, .ix_rd(ix[23:16]), .ix_val(ix[15:0]),
      .iy_v(v[2]), .iy_dst, .iy_rd(iy[23:16]), .iy_val(iy[15:0]), .ox_v(o[0][0]), .ox_dst(o[0][11:1]), .ox_rd(o[0][19:12]), .ox_val(o[0][35:20]), .oy_v(o[0][36]), .oy_dst(o[0][47:37]),
      .oy_rd(o[0][55:48]), .oy_val(o[0][71:56]), .a_v(o[0][72]), .a_rd(o[0][80:73]), .a_val(o[0][96:81]), .e_x(o[0][97]), .e_y(o[0][98]), .e_arr(o[0][99]));
    fnx_nodo #(.NX(NX), .X(i % NX), .Y(i / NX)) u_new (.clk, .attivo, .l_v(v[0]), .l_dst, .l_rd(l[23:16]), .l_val(l[15:0]), .ix_v(v[1]), .ix_dst, .ix_rd(ix[23:16]), .ix_val(ix[15:0]),
      .iy_v(v[2]), .iy_dst, .iy_rd(iy[23:16]), .iy_val(iy[15:0]), .ox_v(o[1][0]), .ox_dst(o[1][11:1]), .ox_rd(o[1][19:12]), .ox_val(o[1][35:20]), .oy_v(o[1][36]), .oy_dst(o[1][47:37]),
      .oy_rd(o[1][55:48]), .oy_val(o[1][71:56]), .a_v(o[1][72]), .a_rd(o[1][80:73]), .a_val(o[1][96:81]), .e_x(o[1][97]), .e_y(o[1][98]), .e_arr(o[1][99]));
    assign o[0][101:100] = '0;
    assign o[1][101:100] = '0;
    assign differs[i] = o[0] != o[1];
    assign {a[i], y[i], x[i]} = {o[1][72], o[1][36], o[1][0]};
  end
  assign bad = |differs;
  assign arrived = {|a, |y, |x};
endmodule
