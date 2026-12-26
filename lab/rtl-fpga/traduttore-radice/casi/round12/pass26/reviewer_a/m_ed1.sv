module ed1(input clk, rst, d, output logic p, n, e); logic l; always @(posedge clk, posedge rst) if (rst) l <= 1'b0; else l <= d; assign p = d & ~l, n = ~d & l, e = d ^ l; endmodule
