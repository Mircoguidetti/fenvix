//T d_pinc
module d_pinc(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
int c; always_ff @(posedge clk) begin if (s) c++; else c-=2; end assign y=c; assign z=c>>>8;
endmodule
