//C clk=2,ck2=4
module sub_g_blk_20042(input [0:0] x, y, output [0:0] z); assign z = x | y; endmodule
module g_blk_20042(input clk, ck2, input [0:0] a, b, input [3:0] c, output logic [0:0] ov0, ov1, ov2, oq0, oq1, oq2, output [0:0] ow0, ow1);
  logic [0:0] v0, v1, v2, q0, q1, q2; wire [0:0] w0, w1; logic [0:0] m [4];
  function automatic logic [0:0] f(input logic [0:0] x, y); logic [0:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = f(v0, q2);
  assign w1 = f(v0, a);
  always_ff @(posedge clk) begin v2 = f(q1, v1);
    for (int i = 0; i < 2; i++) if (c[i]) v2 = ~m[2];
    begin logic [0:0] n1; n1 = q0; q0 <= n1; end
    begin logic [0:0] n2; n2 = ((a - v1) ^ (v1 | w1)); m[c[1:0]] <= n2; end end
  always_ff @(posedge ck2) begin if (c[3]) v0 = (b | v2); end
  always_ff @(posedge clk) begin begin logic [0:0] n1; n1 = (m[c[1:0]] & (m[c[1:0]] ^ q1)); v1 = n1; end
    begin logic [0:0] n2; n2 = m[c[1:0]]; q2 <= n2; end
    begin logic [0:0] n3; n3 = q2; q1 <= n3; end end
  assign ov0 = v0, ov1 = v1, ov2 = v2, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0, ow1 = w1;
endmodule
