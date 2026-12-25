module t_x1(input clk, input [3:0] a, output logic o); localparam X = 4'b1x0x; always_ff @(posedge clk) o <= a == X; endmodule
