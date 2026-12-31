//C clk=2
module sub_u_g_blk4(input [2:0] x, y, output [2:0] z); assign z = x | y; endmodule
module u_g_blk4(input clk, ck2, input [2:0] a, b, input [3:0] c, output logic [2:0] ov0, ov1, ov2, ov3, oq0, oq1, output [2:0] ow0, ow1, ow2, ow3);
  logic [2:0] v0, v1, v2, v3, q0, q1; wire [2:0] w0, w1, w2, w3; logic [2:0] m [4];
  function automatic logic [2:0] f(input logic [2:0] x, y); logic [2:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = c[2] ? v3 : v2;
  assign w1 = v2 & q0;
  assign w2 = v3 & a;
  assign w3 = c[2] ? v2 : v1;
  always @(posedge clk) begin v2 = ((v1 + m[c[1:0]]) - b);
    v3 = ~q1;
    for (int i = 0; i < 3; i++) q1[i] <= b[i];
    if (c[0]) m[c[1:0]] <= (c[0] ? v2 : (w0 & v1));
    q1[1] <= a[0]; end
  always @(posedge clk) begin if (c[0]) q0 <= f(w0, q1);
    for (int i = 0; i < 2; i++) if (c[i]) v1 = f((c[0] ? v1 : w0), v1);
    v0 = (v2 | a); end
  assign ov0 = v0, ov1 = v1, ov2 = v2, ov3 = v3, oq0 = q0, oq1 = q1, ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3;
endmodule
