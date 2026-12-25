// top=t
module t(input clk, we, input [71:0] d, input [3:0] a, input [7:0] s, output logic signed [71:0] y); logic signed [71:0] q; always_ff @(posedge clk) q<=d; assign y=q>>>s; endmodule
