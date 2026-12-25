module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v; initial v = 1; always @* if (f) v = (f & ~f); else v = (!a[0] ? a[0] : (a[0] ? 1'b0 : a[0]));
always_ff @(posedge clk) o <= {8{v}}; assign o2 = v;
endmodule
