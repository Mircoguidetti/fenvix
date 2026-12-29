// systolic array with generate, packed struct ports, signed MAC, saturation
package pk; typedef struct packed { logic v; logic signed [7:0] a; logic signed [7:0] w; } flit_t;
 function automatic logic signed [15:0] sat(input logic signed [20:0] x); if (x > 21'sd32767) return 16'sh7fff; else if (x < -21'sd32768) return 16'sh8000; else return x[15:0]; endfunction
 function automatic logic signed [20:0] rnd(input logic signed [24:0] x, input logic [2:0] s); logic signed [24:0] t; t = x + (25'sd1 <<< s >>> 1); return 21'(t >>> s); endfunction
endpackage
module pe import pk::*; #(parameter int ID=0) (input logic clk, rst_n, input flit_t i, output flit_t o, input logic signed [23:0] ps, output logic signed [23:0] pso);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin o <= '0; pso <= '0; end else begin o <= i; if (i.v) pso <= ps + 24'(i.a * i.w) + ID; else pso <= ps; end
endmodule
module a1x import pk::*; #(parameter N=10) (input logic clk, rst_n, input flit_t [N-1:0] in, input logic [2:0] sh, output logic signed [15:0] y [N], output flit_t [N-1:0] tail);
 flit_t f [N][N+1]; logic signed [23:0] p [N+1][N];
 for (genvar r=0;r<N;r++) begin : g assign f[r][0]=in[r]; assign p[0][r]='0; assign tail[r]=f[r][N];
  for (genvar c=0;c<N;c++) begin : h pe #(.ID(r*N+c)) u(.clk,.rst_n,.i(f[r][c]),.o(f[r][c+1]),.ps(p[r][c]),.pso(p[r+1][c])); end
  assign y[r]=sat(rnd(25'(p[N][r]),sh)); end
endmodule
