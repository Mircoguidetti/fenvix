// MAC array with instances, signed/unsigned zero point, saturation, rounding
package a02p; typedef struct packed {logic valid; logic signed [7:0] d; logic [1:0] tag;} beat_t;
 function automatic logic signed [7:0] sat(input logic signed [31:0] x); if (x > 127) return 8'sd127; else if (x < -128) return -8'sd128; else return x[7:0]; endfunction
 function automatic logic signed [31:0] rnd(input logic signed [31:0] x, input logic [4:0] s); logic signed [31:0] h; h = (s==0) ? 0 : (32'sd1 <<< (s-5'd1)); 
   if (x[31]) h = h - 32'sd1; return (x + h) >>> s; endfunction endpackage
module a02pe import a02p::*; (input logic clk, clr, en, input beat_t w, input beat_t a, input logic [7:0] zp, output beat_t wo, ao, output logic signed [23:0] acc);
  logic signed [8:0] az; assign az = $signed({a.d[7],a.d}) - $signed({1'b0,zp});
  logic signed [16:0] pr; always_ff @(posedge clk) begin wo <= w; ao <= a; if (clr) begin acc <= '0; pr <= '0; end else if (en & w.valid & a.valid) begin pr <= w.d * az; acc <= acc + pr; end end
endmodule
module a02 import a02p::*; #(parameter R=3, C=2)(input logic clk, clr, en, input beat_t [R-1:0] a, input beat_t [C-1:0] w, input logic [7:0] zp, input logic [4:0] sh, input logic [2:0] sel, output logic signed [7:0] y, output logic [R-1:0][C-1:0] sg);
  beat_t h [R][C+1]; beat_t v [R+1][C]; logic signed [23:0] acc [R][C];
  for (genvar r=0;r<R;r++) begin : gr assign h[r][0] = a[r];
   for (genvar c=0;c<C;c++) begin : gc if (r==0) assign v[0][c] = w[c];
    a02pe u(.clk, .clr, .en, .w(v[r][c]), .a(h[r][c]), .zp, .wo(v[r+1][c]), .ao(h[r][c+1]), .acc(acc[r][c])); assign sg[r][c] = acc[r][c] < 0; end end
  always_comb begin y = '0; for (int r=0;r<R;r++) for (int c=0;c<C;c++) if (sel == 3'(r*C+c)) y = sat(rnd(32'(acc[r][c]), sh)); end
endmodule
