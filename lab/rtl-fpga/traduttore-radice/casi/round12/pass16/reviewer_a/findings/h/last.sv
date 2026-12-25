module t_1(input clk, input [7:0] a, output logic [7:0] o); localparam X = 4'b1x0x; always_ff @(posedge clk) if (a[3:0] == X) o <= 1; else o <= 2; endmodule
module t_2(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[3:0] == 4'b1x0x) o <= 1; else o <= 2; endmodule
module t_3(input clk, input [7:0] a, output logic [7:0] o); localparam Z = 1'bz; always_ff @(posedge clk) if (a[0] === Z) o <= 1; else o <= 2; endmodule
module t_4(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[3:0] == 'x) o <= 1; else o <= 2; endmodule
module t_5(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[3:0] > 4'b10xx) o <= 1; else o <= 2; endmodule
module t_6(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) if (a[3:0] == {2'b1x, 2'b00}) o <= 1; else o <= 2; endmodule
module t_7(input clk, input [7:0] a, output logic [7:0] o); typedef enum logic [2:0] {A = 3'b001, B = 3'b010, C = 3'bxxx} e; e s; always_comb s = a[0] ? A : a[1] ? B : C; always_ff @(posedge clk) if (s == C) o <= 1; else o <= 2; endmodule
