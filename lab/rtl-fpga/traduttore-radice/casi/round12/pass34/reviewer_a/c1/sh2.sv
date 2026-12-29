module s(input [3:0] en = 4'd3, input clk, d, output logic q, output [3:0] o); always_ff @(posedge clk) if (en[1]) q <= d; assign o = en; endmodule
module t(input clk, d, output q, output [3:0] o); logic [3:0] off; assign off[0] = d;
 s u(.en(off),.clk,.d,.q,.o); endmodule
