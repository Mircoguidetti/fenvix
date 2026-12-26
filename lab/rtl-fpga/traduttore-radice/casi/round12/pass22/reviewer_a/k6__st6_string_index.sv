// st6 string index
module t(input [7:0] a, output [31:0] g, h); localparam string S = "abc"; localparam [7:0] C = S[1]; localparam int L = S.len(); assign g = C + L; assign h = 98 + 3; endmodule
