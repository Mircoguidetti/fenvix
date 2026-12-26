// st7 vector string shift len
module t(input [7:0] a, output [31:0] g, h); localparam [8*4-1:0] S = "ab"; assign g = S; assign h = 32'h6162; endmodule
