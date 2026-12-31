//C clk=2
module sub_g_blk_20082(input [2:0] x, y, output [2:0] z); assign z = x + y; endmodule
module g_blk_20082(input clk, ck2, input [2:0] a, b, input [3:0] c, output logic [2:0] ov0, ov1, ov2, oq0, oq1, oq2, output [2:0] ow0, ow1, ow2);
  logic [2:0] v0, v1, v2, q0, q1, q2; wire [2:0] w0, w1, w2;
  function automatic logic [2:0] f(input logic [2:0] x, y); logic [2:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = f(q2, b);
  assign w1 = q0 + q0;
  sub_g_blk_20082 uw2(v2, b, w2);
  always_ff @(posedge clk) begin q0 <= ~w2;
    if (c[2]) v0[1] = v0[1];
    v1[1] = v0[0];
    begin logic [2:0] n1; n1 = w2; q1 <= n1; end
    v0 = q2;
    if (c[2]) q1 <= f((w1 | q2), q2); end
  always @(posedge clk) begin begin logic [2:0] n1; n1 = (f(q1, w2) & (v1 & w1)); q2 <= n1; end
    for (int i = 0; i < 2; i++) if (c[i]) q2 <= q1; end
  always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) v2[i] = w1[i]; end
  assign ov0 = v0, ov1 = v1, ov2 = v2, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0, ow1 = w1, ow2 = w2;
endmodule
