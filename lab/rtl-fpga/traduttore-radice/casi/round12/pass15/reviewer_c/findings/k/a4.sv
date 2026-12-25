module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v; initial v = 1; always @* if (!f) v = en & f; else v = 0;
wire w = v | en; always_ff @(posedge clk) o <= {8{w}}; assign o2 = w;
endmodule
