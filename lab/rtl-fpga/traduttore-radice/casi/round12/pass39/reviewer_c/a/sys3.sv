// PE with struct ports, array of structs across generate grid, mixed fields
package pk; typedef struct packed {logic v; logic last; logic signed [7:0] d;} flit_t; typedef struct packed {logic v; logic signed [18:0] s;} sum_t; endpackage
module pe3 import pk::*; (input clk, input rst, input flit_t i, output flit_t o, input sum_t si, output sum_t so, input logic wl, input logic signed [7:0] w);
  logic signed [7:0] wq;
  always_ff @(posedge clk) if (wl) wq <= w;
  always_ff @(posedge clk) if (rst) begin o <= '0; so <= '0; end else begin
    o <= i; so.v <= i.v & si.v; if (i.v) so.s <= si.s + i.d*wq; end
endmodule
module sys3 import pk::*; #(parameter N=5)(input clk, input rst, input flit_t [N-1:0] in, input logic [N-1:0] wl, input logic signed [N-1:0][7:0] w, output sum_t [N-1:0] out, output flit_t [N-1:0] fo);
  flit_t h [N][N+1]; sum_t v [N+1][N];
  for (genvar r=0;r<N;r++) begin assign h[r][0]=in[r]; assign fo[r]=h[r][N]; assign v[0][r]='{v:1'b1,s:'0}; assign out[r]=v[N][r];
   for (genvar c=0;c<N;c++) pe3 u(.clk,.rst,.i(h[r][c]),.o(h[r][c+1]),.si(v[r][c]),.so(v[r+1][c]),.wl(wl[r]),.w(w[c])); end
endmodule
