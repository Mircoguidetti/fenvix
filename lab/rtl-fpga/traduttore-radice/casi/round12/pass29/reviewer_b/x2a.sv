module x2a (input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'bxx; localparam int W = P ? 3 : 5; assign y = a >> W; endmodule
