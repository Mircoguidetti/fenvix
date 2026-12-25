//T d_initreg
module d_initreg(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] c=8'h80; logic t=1; always_ff @(posedge clk) begin c<=c+1; t<=~t; end assign y=c; assign z=t;
endmodule
