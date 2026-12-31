//C clk=2
module sub_g_blk_20021(input [0:0] x, y, output [0:0] z); assign z = x & y; endmodule
module g_blk_20021(input clk, ck2, input [0:0] a, b, input [3:0] c, output logic [0:0] ov0, ov1, ov2, oq0, oq1, oq2, oq3, output [0:0] ow0, ow1, ow2);
  logic [0:0] v0, v1, v2, q0, q1, q2, q3; wire [0:0] w0, w1, w2; logic [0:0] m [4];
  function automatic logic [0:0] f(input logic [0:0] x, y); logic [0:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  sub_g_blk_20021 uw0(v1, q2, w0);
  sub_g_blk_20021 uw1(v1, q0, w1);
  assign w2 = v2;
  always @(posedge clk) begin begin logic [0:0] n1; n1 = v1; if (c[0]) q3 <= n1; end
    m[c[1:0]] <= (w2 + (q2 | v0));
    v1 = (~v1 - v0);
    begin logic [0:0] n2; n2 = b; if (c[3]) q1 <= n2; end
    v2 = f((w0 - m[2]), q3);
    begin logic [0:0] n3; n3 = w0; v1 = n3; end end
  always @(negedge clk) begin begin logic [0:0] n1; n1 = q1; if (c[3]) q0 <= n1; end
    begin logic [0:0] n2; n2 = w2; q0 <= n2; end end
  always @(posedge clk) begin if (c[2]) v0 = q2;
    q2 <= (f(q2, m[2]) - ~w2);
    v0 = q0; end
  assign ov0 = v0, ov1 = v1, ov2 = v2, oq0 = q0, oq1 = q1, oq2 = q2, oq3 = q3, ow0 = w0, ow1 = w1, ow2 = w2;
endmodule
