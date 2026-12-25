//T d_delay
module d_delay(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire [7:0] #1 w=a; assign #2 y=w; always @(posedge clk) z <= #1 {a,b};
endmodule
