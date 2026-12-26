module k3(input [15:0] a, output [15:0] w);
 localparam logic [8:1] EN = 8'hff; localparam int N = 0; localparam int K = EN[N] ? 5 : 6; assign w = K;
endmodule
