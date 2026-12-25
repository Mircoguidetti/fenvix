//T d_clkvec
module d_clkvec(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [1:0] ck; assign ck={~clk,clk}; always_ff @(posedge ck[1]) y<=a; always_ff @(posedge ck[0]) z<=b;
endmodule
