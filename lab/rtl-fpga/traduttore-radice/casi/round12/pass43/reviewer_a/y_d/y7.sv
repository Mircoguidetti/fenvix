module y7(input clk, input a, output logic [3:0] y); localparam logic [1:0] W = 2'd2; wire [1:0] w = W; logic [3:0] t; always @(w) t <= 4'd5 + w; assign y = t; endmodule
