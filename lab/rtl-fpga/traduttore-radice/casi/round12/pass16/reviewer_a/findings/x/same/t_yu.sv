module t_yu(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = ({1'b0,a} > 17'h1ffff); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
