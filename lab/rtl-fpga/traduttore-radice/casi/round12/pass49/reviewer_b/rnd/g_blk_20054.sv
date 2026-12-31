//C clk=2
module sub_g_blk_20054(input [2:0] x, y, output [2:0] z); assign z = x + y; endmodule
module g_blk_20054(input clk, ck2, input [2:0] a, b, input [3:0] c, output logic [2:0] ov0, ov1, ov2, oq0, oq1, oq2, oq3, output [2:0] ow0, ow1, ow2);
  logic [2:0] v0, v1, v2, q0, q1, q2, q3; wire [2:0] w0, w1, w2;
  function automatic logic [2:0] f(input logic [2:0] x, y); logic [2:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = c[2] ? q2 : v0;
  assign w1 = w0;
  assign w2 = q1;
  always_ff @(posedge clk) begin begin logic [2:0] n1; n1 = (c[1] ? q3 : w1); v1 = n1; end
    q2 <= (f(v2, v1) ^ w0);
    v0 = (c[0] ? (q3 & q0) : (q3 & w0));
    for (int i = 0; i < 2; i++) if (c[i]) q1[2] <= q1[0]; end
  always @(posedge clk) begin for (int i = 0; i < 2; i++) if (c[i]) v2 = q3;
    q0[2] <= q0[1];
    for (int i = 0; i < 2; i++) if (c[i]) q3 <= (c[3] ? v1 : f(b, w1));
    if (c[1]) q0 <= f(q3, q1);
    begin logic [2:0] n1; n1 = (c[0] ? (v0 | a) : (w2 | a)); if (c[3]) v2 = n1; end end
  assign ov0 = v0, ov1 = v1, ov2 = v2, oq0 = q0, oq1 = q1, oq2 = q2, oq3 = q3, ow0 = w0, ow1 = w1, ow2 = w2;
endmodule
