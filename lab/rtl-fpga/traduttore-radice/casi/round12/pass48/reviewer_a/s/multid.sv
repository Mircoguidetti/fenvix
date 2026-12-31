
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [3:0][1:0][3:0] m; always_ff @(posedge clk) if (en) m[i[1:0]][j[0]] <= a[3:0]; else m[i[1:0]] <= b[7:0]; assign y = m;
endmodule
