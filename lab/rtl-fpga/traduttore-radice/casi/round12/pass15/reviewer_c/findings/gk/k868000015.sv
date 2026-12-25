module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v; initial v = 1; always @* if (en) v = ((a[1] | f) & ~(a[1] | f)); else v = (f & ~f);
always_ff @(posedge clk) o <= {8{v}}; assign o2 = v;
endmodule
