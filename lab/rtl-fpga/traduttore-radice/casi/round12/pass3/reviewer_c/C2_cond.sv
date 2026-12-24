module C2_cond(input clk, input s, a, b, input [3:0] p, q, output logic [3:0] y);
  logic t;
  always @* begin
    if (s) t = a;
    if (t) y = p; else y = q;
    t = b;
  end
endmodule
