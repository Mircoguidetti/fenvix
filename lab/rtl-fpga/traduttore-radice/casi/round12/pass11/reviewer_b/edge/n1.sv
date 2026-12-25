// top=t
module t(input clk, input [71:0] d, output logic [71:0] m, output logic p); logic [71:0] r; always_ff @(posedge clk) r<=d; assign p=^r; assign m=r; endmodule
