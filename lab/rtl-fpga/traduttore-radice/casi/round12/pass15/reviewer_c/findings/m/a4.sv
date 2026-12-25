module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v = 1; always_comb v = ~en; wire r = ~v; always_ff @(posedge clk or posedge r) if (r) o <= 8'h77; else o <= o + a; assign o2 = 0;
endmodule
