//C clk=2,ck2=4
module sub_u_g_blk1(input [0:0] x, y, output [0:0] z); assign z = x | y; endmodule
module u_g_blk1(input clk, ck2, input [0:0] a, b, input [3:0] c, output logic [0:0] ov0, ov1, oq0, oq1, oq2, output [0:0] ow0, ow1, ow2);
  logic [0:0] v0, v1, q0, q1, q2; wire [0:0] w0, w1, w2;
  function automatic logic [0:0] f(input logic [0:0] x, y); logic [0:0] t; t = x; if (y[0]) t = t + 1; return t ^ y; endfunction
  assign w0 = c[2] ? q0 : q2;
  assign w1 = c[2] ? w0 : q2;
  assign w2 = w0;
  always @(posedge clk) begin if (c[2]) q0 <= ((w0 | q1) | (w2 | w1));
    q2 <= b;
    v0 = q0; end
  always_ff @(posedge clk) begin begin logic [0:0] n1; n1 = (q2 + f(a, q0)); q1 <= n1; end
    v1 = (c[0] ? b : q0); end
  assign ov0 = v0, ov1 = v1, oq0 = q0, oq1 = q1, oq2 = q2, ow0 = w0, ow1 = w1, ow2 = w2;
endmodule
