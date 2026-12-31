//C clk=2
module sub_g_blk_20039(input [0:0] x, y, output [0:0] z); assign z = x | y; endmodule
module g_blk_20039(input clk, ck2, input [0:0] a, b, input [3:0] c, output logic [0:0] ov0, ov1, ov2, ov3, oq0, oq1, oq2, oq3, output [0:0] ow0);
  logic [0:0] v0, v1, v2, v3, q0, q1, q2, q3; wire [0:0] w0;
  function automatic logic [0:0] f(input logic [0:0] x, y); logic [0:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = c[2] ? v2 : v1;
  always_ff @(posedge clk) begin begin logic [0:0] n1; n1 = w0; q1 <= n1; end
    v0 = (a & (v3 | v2));
    v3 = (c[3] ? (c[3] ? a : v0) : v3);
    v0 = (w0 ^ a);
    q3 <= q1; end
  always_ff @(posedge clk) begin v1 = (c[1] ? v3 : w0);
    v2 = (b & (q3 - q2));
    q2 <= ((v1 | q3) ^ q3);
    q0 <= q2;
    for (int i = 0; i < 2; i++) if (c[i]) v1 = b;
    v2 = q0; end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, oq2 = q2, oq3 = q3, ow0 = w0;
endmodule
