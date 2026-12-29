module t(input logic clk, input logic [7:0] a, output integer y, output logic [35:0] z); integer i; always @* begin i = a; i = i - 200; y = i / 3; z = i; end endmodule
