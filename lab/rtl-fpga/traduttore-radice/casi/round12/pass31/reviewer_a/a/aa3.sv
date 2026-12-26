module t(input clk, input [3:0] sel, input [31:0] a, b, output logic [31:0] y, output logic f);
  logic [31:0] r; logic c;
  always_comb begin
    case (1'b1) sel[0]: {c, r} = a + b; sel[1] & ~sel[0]: {c, r} = a - b; ~sel[1] & ~sel[0]: {c, r} = {1'b0, a & b}; endcase
    f = r == 0; y = r; if (c) y = ~r;
  end
endmodule
