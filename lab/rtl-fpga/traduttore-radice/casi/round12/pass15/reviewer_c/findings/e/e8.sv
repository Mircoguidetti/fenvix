module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
default clocking cb @(posedge clk); endclocking always @(posedge clk) o <= ##1 a; assign o2 = 0;
endmodule
