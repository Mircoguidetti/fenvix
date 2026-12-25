module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [3:0][7:0] x; assign x[0]=d; for (genvar i=1;i<4;i++) always_ff @(posedge clk) x[i]<=x[i-1]; assign o=x[3]; endmodule
