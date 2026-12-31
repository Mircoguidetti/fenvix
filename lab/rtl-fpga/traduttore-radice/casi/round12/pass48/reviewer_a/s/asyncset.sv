
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_ff @(posedge clk or posedge rst or posedge en) if (rst) y <= 0; else if (en) y <= '1; else y <= a;
endmodule
