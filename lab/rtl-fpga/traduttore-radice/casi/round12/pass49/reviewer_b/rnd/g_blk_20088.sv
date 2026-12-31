//C clk=2
module sub_g_blk_20088(input [2:0] x, y, output [2:0] z); assign z = x ^ y; endmodule
module g_blk_20088(input clk, ck2, input [2:0] a, b, input [3:0] c, output logic [2:0] ov0, ov1, ov2, ov3, oq0, oq1, oq2, output [2:0] ow0);
  logic [2:0] v0, v1, v2, v3, q0, q1, q2; wire [2:0] w0;
  function automatic logic [2:0] f(input logic [2:0] x, y); logic [2:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  sub_g_blk_20088 uw0(v1, v3, w0);
  always @(posedge clk) begin begin logic [2:0] n1; n1 = q0; v1 = n1; end
    begin logic [2:0] n2; n2 = v3; q1 <= n2; end end
  always_ff @(posedge clk) begin v2 = ((v2 | v0) + (c[0] ? v3 : v2)); end
  always_ff @(posedge clk) begin v3 = (w0 | (q1 - v1));
    if (c[1]) v0 = f((a ^ v3), w0);
    for (int i = 0; i < 2; i++) if (c[i]) q2 <= ~b;
    begin logic [2:0] n1; n1 = ~a; q2 <= n1; end end
  always @(posedge clk) begin q0 <= (q0 + q2); end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0;
endmodule
