module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v; initial v = 1; always @* begin v = 0; if (a[1:0] == 1 && a[1:0] == 2) v = 1; end  always_ff @(posedge clk) o <= {8{v}}; assign o2 = v;
endmodule
