module ff #(parameter W=4, parameter RV=1)(input clk_i, input rst_ni, input [W-1:0] d_i, output logic [W-1:0] q_o);
always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q_o <= RV; else q_o <= d_i;
endmodule
module t(input clk, input rst, input [7:0] x, output [7:0] y, output [3:0] z, output [7:0] w);
wire rn = ~rst; logic r2; assign r2 = !rn;
ff #(8,8'h3c) a(clk, rn, x, y); ff #(4,5) b(clk, ~r2, y[3:0], z); ff #(8,8'h11) c(clk, !rst, x^y, w);
endmodule
