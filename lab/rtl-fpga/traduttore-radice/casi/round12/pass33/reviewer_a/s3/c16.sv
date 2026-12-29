interface bus; logic [3:0] w; assign w = 4'd6; endinterface
module t(input clk, output logic [3:0] y); bus b(); initial y = b.w; always_ff @(posedge clk) y <= y + b.w; endmodule
