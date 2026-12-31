//C clk=2
module sub_g_blk_7(input [7:0] x, y, output [7:0] z); assign z = x ^ y; endmodule
module g_blk_7(input clk, ck2, input [7:0] a, b, input [3:0] c, output logic [7:0] ov0, ov1, ov2, ov3, oq0, oq1, oq2, output [7:0] ow0, ow1);
  logic [7:0] v0, v1, v2, v3, q0, q1, q2; wire [7:0] w0, w1;
  function automatic logic [7:0] f(input logic [7:0] x, y); logic [7:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = v1;
  assign w1 = c[2] ? q2 : b;
  always_ff @(posedge clk) begin q1 <= ((c[1] ? v2 : q2) | f(b, q2));
    v1 = (~q1 | (a & w1));
    begin logic [7:0] n1; n1 = ((a + w0) - (v2 & a)); if (c[1]) q0 <= n1; end
    begin logic [7:0] n2; n2 = v1[2]; if (c[3]) q2[1] <= n2; end end
  always_ff @(negedge clk) begin v2 = (f(w1, v3) + v1);
    v0 = q0;
    v0 = q1;
    v2[1] = q1[6];
    begin logic [7:0] n1; n1 = q1; v3 = n1; end end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0, ow1 = w1;
endmodule
