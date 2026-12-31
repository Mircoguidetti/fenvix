module t(input clk, input [63:0] a, output logic [127:0] y);
 assign y = a * {a[31:0], a[63:32]} + 128'(signed'(a[7:0]));
endmodule
