module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l; always_latch if (clk) l <= #1 en; always_ff @(posedge clk) o <= {8{l}}; assign o2 = 0;
endmodule
