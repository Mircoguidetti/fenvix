//C clk=2
module sub_g_blk_13(input [3:0] x, y, output [3:0] z); assign z = x | y; endmodule
module g_blk_13(input clk, ck2, input [3:0] a, b, input [3:0] c, output logic [3:0] ov0, ov1, ov2, ov3, oq0, oq1, oq2, output [3:0] ow0, ow1, ow2);
  logic [3:0] v0, v1, v2, v3, q0, q1, q2; wire [3:0] w0, w1, w2;
  function automatic logic [3:0] f(input logic [3:0] x, y); logic [3:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  sub_g_blk_13 uw0(q2, q1, w0);
  assign w1 = q2;
  assign w2 = v0 + v2;
  always_ff @(posedge clk) begin begin logic [3:0] n1; n1 = b[0]; v2[2] = n1; end
    for (int i = 0; i < 4; i++) q0[i] <= a[i];
    v0 = ((v1 & q0) & f(q0, v2));
    if (c[0]) q0 <= v1; end
  always @(posedge clk) begin v3 = w1;
    v3 = v0; end
  always @(posedge clk) begin q1 <= (f(w1, w1) ^ (b & v1));
    begin logic [3:0] n1; n1 = ((w1 ^ q2) & v0); q2 <= n1; end
    for (int i = 0; i < 4; i++) q2[i] <= v2[i];
    if (c[3]) v1[0] = w2[0]; end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0, ow1 = w1, ow2 = w2;
endmodule
