module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v; initial v = 1; always @* case (a[1:0]) 0: v = a[0]; 1: v = a[1]; 2: v = a[0]; default: v = 0; endcase  always_ff @(posedge clk) o <= {8{v}}; assign o2 = v;
endmodule
