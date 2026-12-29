module t(input logic clk, input logic [31:0] a, b, output logic [3:0] y);
 always_ff @(posedge clk) if (a == 32'h1234_5678) y <= 1; else if (b == 32'h8765_4321) y <= 2; else y <= 0;
endmodule
