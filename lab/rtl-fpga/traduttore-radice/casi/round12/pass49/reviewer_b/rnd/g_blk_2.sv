//C clk=2
module sub_g_blk_2(input [2:0] x, y, output [2:0] z); assign z = x & y; endmodule
module g_blk_2(input clk, ck2, input [2:0] a, b, input [3:0] c, output logic [2:0] ov0, ov1, ov2, ov3, oq0, oq1, oq2, output [2:0] ow0, ow1);
  logic [2:0] v0, v1, v2, v3, q0, q1, q2; wire [2:0] w0, w1;
  function automatic logic [2:0] f(input logic [2:0] x, y); logic [2:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  sub_g_blk_2 uw0(q0, v2, w0);
  assign w1 = f(v1, b);
  always @(posedge clk) begin q2 <= f((b - q1), v0);
    if (c[1]) v3 = (c[2] ? q2 : (w1 | v3));
    begin logic [2:0] n1; n1 = (v0 - v3); q1 <= n1; end
    begin logic [2:0] n2; n2 = v3; if (c[3]) v1 = n2; end end
  always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) v2[i] = w0[i];
    begin logic [2:0] n1; n1 = b[2]; v0[2] = n1; end
    if (c[0]) v2 = (f(q1, w1) - v2);
    begin logic [2:0] n2; n2 = w1[0]; q0[0] <= n2; end
    if (c[0]) v0[1] = q2[2]; end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0, ow1 = w1;
endmodule
