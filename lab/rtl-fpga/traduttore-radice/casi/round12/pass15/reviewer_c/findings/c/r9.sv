module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic q = 1; always_comb q = en; always_ff @(posedge clk or negedge q) if (!q) o <= 7; else o <= a; assign o2 = 0;
endmodule
