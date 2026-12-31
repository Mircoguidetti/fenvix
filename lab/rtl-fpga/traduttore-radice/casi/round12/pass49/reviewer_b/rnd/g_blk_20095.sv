//C clk=2
module sub_g_blk_20095(input [0:0] x, y, output [0:0] z); assign z = x & y; endmodule
module g_blk_20095(input clk, ck2, input [0:0] a, b, input [3:0] c, output logic [0:0] ov0, ov1, ov2, ov3, oq0, oq1, oq2, oq3, output [0:0] ow0, ow1, ow2);
  logic [0:0] v0, v1, v2, v3, q0, q1, q2, q3; wire [0:0] w0, w1, w2; logic [0:0] m [4];
  function automatic logic [0:0] f(input logic [0:0] x, y); logic [0:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = f(v3, q1);
  sub_g_blk_20095 uw1(v1, v0, w1);
  assign w2 = v1 ^ w1;
  always_ff @(posedge clk) begin if (c[3]) m[c[1:0]] <= ~a; end
  always @(negedge clk) begin v2 = (q0 + (v0 + a));
    if (c[2]) v3 = (v2 - q1); end
  always @(posedge clk) begin begin logic [0:0] n1; n1 = v2; q2 <= n1; end end
  always @(negedge clk) begin begin logic [0:0] n1; n1 = (c[3] ? m[c[1:0]] : f(a, m[c[1:0]])); v1 = n1; end
    if (c[2]) q0 <= v3;
    q1 <= f(m[2], w2);
    v0 = w0;
    v0 = (c[2] ? (v2 ^ v3) : (c[3] ? q2 : m[c[1:0]]));
    q3 <= f((w0 - v3), w2); end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, oq2 = q2, oq3 = q3, ow0 = w0, ow1 = w1, ow2 = w2;
endmodule
