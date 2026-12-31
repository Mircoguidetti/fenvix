//C clk=2
module sub_g_blk_20015(input [3:0] x, y, output [3:0] z); assign z = x & y; endmodule
module g_blk_20015(input clk, ck2, input [3:0] a, b, input [3:0] c, output logic [3:0] ov0, ov1, ov2, ov3, oq0, oq1, oq2, oq3, output [3:0] ow0, ow1, ow2);
  logic [3:0] v0, v1, v2, v3, q0, q1, q2, q3; wire [3:0] w0, w1, w2;
  function automatic logic [3:0] f(input logic [3:0] x, y); logic [3:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  sub_g_blk_20015 uw0(q1, b, w0);
  assign w1 = f(v1, v3);
  assign w2 = v1;
  always @(posedge clk) begin begin logic [3:0] n1; n1 = (c[3] ? ~w2 : a); q3 <= n1; end
    v1 = w1;
    q3 <= q2;
    v1[3] = b[1]; end
  always @(posedge clk) begin v2 = v3; end
  always @(posedge clk) begin begin logic [3:0] n1; n1 = (~v3 & (b ^ q0)); q0 <= n1; end end
  always_ff @(posedge clk) begin q1[3] <= v0[1];
    if (c[2]) v3 = v1;
    v0 = q1;
    if (c[2]) q2 <= q0;
    begin logic [3:0] n1; n1 = ((w2 | v1) & q0); v3 = n1; end end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, oq2 = q2, oq3 = q3, ow0 = w0, ow1 = w1, ow2 = w2;
endmodule
