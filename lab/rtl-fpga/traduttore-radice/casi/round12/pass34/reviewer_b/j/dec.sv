module t(input logic clk, input logic [31:0] a, input logic irq, input logic [31:0] vec, output logic [3:0] y);
 always_ff @(posedge clk) if (a == vec) y <= 1; else if (a == 32'h8000_0010) y <= 2; else if (irq) y <= 3; else y <= 0;
endmodule
