
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [3:0] P = 20; localparam signed Q = 8'hff; localparam signed [7:0] R = 8'hff; localparam S = 4'shf; assign o = P + a; assign e = 4 + a;
endmodule
