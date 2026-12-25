module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v; initial v = 0; always @* if (a[2]) v = 1; else v = ~(~(f | ~f));
always_ff @(posedge clk) o <= {8{v}}; assign o2 = v;
endmodule
