//C clk=2
module b_pwm(input clk, input rst, input [3:0] duty, output o, output oc); reg [3:0] c; always @(posedge clk or posedge rst) if (rst) c <= 0; else c <= c + 1; assign o = c < duty; reg oq; always @(posedge clk) oq <= o; assign oc = oq & clk; endmodule
