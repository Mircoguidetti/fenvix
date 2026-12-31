//C clk=2
module sub_g_blk_20071(input [3:0] x, y, output [3:0] z); assign z = x & y; endmodule
module g_blk_20071(input clk, ck2, input [3:0] a, b, input [3:0] c, output logic [3:0] ov0, ov1, ov2, oq0, oq1, oq2, output [3:0] ow0, ow1);
  logic [3:0] v0, v1, v2, q0, q1, q2; wire [3:0] w0, w1;
  function automatic logic [3:0] f(input logic [3:0] x, y); logic [3:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = v2;
  assign w1 = v2;
  always_ff @(negedge clk) begin begin logic [3:0] n1; n1 = (c[0] ? (q0 & q2) : w1); q2 <= n1; end
    if (c[3]) q2 <= b;
    begin logic [3:0] n2; n2 = v1; if (c[0]) q0 <= n2; end end
  always_ff @(posedge clk) begin if (c[2]) v2 = b;
    v0 = v1;
    q1 <= q1;
    v1 = w1;
    begin logic [3:0] n1; n1 = q1[1]; if (c[3]) v0[2] = n1; end end
  assign ov0 = v0, ov1 = v1, ov2 = v2, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0, ow1 = w1;
endmodule
