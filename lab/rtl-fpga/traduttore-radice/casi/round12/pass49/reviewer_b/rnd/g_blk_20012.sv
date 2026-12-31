//C clk=2,ck2=4
module sub_g_blk_20012(input [2:0] x, y, output [2:0] z); assign z = x & y; endmodule
module g_blk_20012(input clk, ck2, input [2:0] a, b, input [3:0] c, output logic [2:0] ov0, ov1, ov2, ov3, oq0, oq1, output [2:0] ow0, ow1);
  logic [2:0] v0, v1, v2, v3, q0, q1; wire [2:0] w0, w1;
  function automatic logic [2:0] f(input logic [2:0] x, y); logic [2:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = c[2] ? v1 : q0;
  sub_g_blk_20012 uw1(v0, q0, w1);
  always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) v1[i] = v0[i];
    v1 = (c[2] ? (c[3] ? v2 : w0) : f(q1, q0)); end
  always_ff @(negedge ck2) begin v0 = v2; end
  always_ff @(posedge clk) begin if (c[0]) v2 = f(b, b);
    begin logic [2:0] n1; n1 = v3; q0 <= n1; end
    for (int i = 0; i < 2; i++) if (c[i]) q1 <= (v1 & f(q1, v1));
    v3 = b; end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, ow0 = w0, ow1 = w1;
endmodule
