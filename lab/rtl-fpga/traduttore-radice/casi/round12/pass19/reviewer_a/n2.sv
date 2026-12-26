module t_o1(input clk, input [15:0] a, output logic [7:0] y); logic hit; initial hit = 1'b1; always @* hit = a % 100 == 0 && a / 100 == 7; always_ff @(posedge clk) if (hit) y <= y + 1; endmodule
module t_o2(input clk, input [31:0] a, input [4:0] s, output logic [7:0] y); logic hit; initial hit = 1'b1; always @* hit = (a >> s) == 32'h1234; always_ff @(posedge clk) if (hit) y <= y + 1; endmodule
