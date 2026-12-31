//C clk=2,ck2=6@1
module sub_g_blk_20023(input [2:0] x, y, output [2:0] z); assign z = x + y; endmodule
module g_blk_20023(input clk, ck2, input [2:0] a, b, input [3:0] c, output logic [2:0] ov0, ov1, ov2, oq0, oq1, oq2, oq3, output [2:0] ow0, ow1, ow2, ow3);
  logic [2:0] v0, v1, v2, q0, q1, q2, q3; wire [2:0] w0, w1, w2, w3; logic [2:0] m [4];
  function automatic logic [2:0] f(input logic [2:0] x, y); logic [2:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = c[2] ? q3 : b;
  assign w1 = c[2] ? v1 : v0;
  assign w2 = f(q2, v1);
  assign w3 = c[2] ? v2 : q0;
  always_ff @(posedge clk) begin if (c[0]) v0 = (c[3] ? q1 : v0);
    m[c[3:2]] <= q3;
    q0 <= ((q3 + w0) - f(w3, b));
    for (int i = 0; i < 2; i++) if (c[i]) q1 <= (c[2] ? (c[1] ? q3 : w3) : (q2 ^ v2)); end
  always_ff @(posedge ck2) begin v1 = ~a;
    q3 <= (c[2] ? w1 : q0); end
  always_ff @(posedge clk) begin begin logic [2:0] n1; n1 = (w2 ^ (c[1] ? v2 : b)); v2 = n1; end
    q2 <= (c[1] ? (w0 | w2) : v1); end
  assign ov0 = v0, ov1 = v1, ov2 = v2, oq0 = q0, oq1 = q1, oq2 = q2, oq3 = q3, ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3;
endmodule
