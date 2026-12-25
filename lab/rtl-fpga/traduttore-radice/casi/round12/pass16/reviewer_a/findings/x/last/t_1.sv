module t_1(input clk, input [7:0] a, output logic [7:0] o); localparam X = 4'b1x0x; always_ff @(posedge clk) if (a[3:0] == X) o <= 1; else o <= 2; endmodule
