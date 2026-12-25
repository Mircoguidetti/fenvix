module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v; initial v = 1; always @* v = en; logic l; always @* if (v) l = 1; assign o = {8{l}}; assign o2 = 0;
endmodule
