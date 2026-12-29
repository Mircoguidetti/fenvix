`define D ((70'h46 % 1'sh1) % (70'h46 % 1'sh1))
module z1(input a, output [63:0] o0); wire [119:0] v1; wire [6:0] c = 7'h7f; assign v1 = !(|($signed(c[4:2]))); assign o0 = ~&({$signed((a >= v1[106:22])), `D}); endmodule
module z2(input a, output [63:0] o0); wire [119:0] v1; assign v1 = 0; assign o0 = ~&({$signed((a >= v1[106:22])), `D}); endmodule
module z3(input a, output [63:0] o0); wire [7:0] v1; assign v1 = 0; assign o0 = ~&({a >= v1[3:0], `D}); endmodule
module z4(input a, output [63:0] o0); wire [7:0] v1; assign v1 = 0; assign o0 = ~&({a >= v1, `D}); endmodule
module z5(input a, output [63:0] o0); wire [119:0] v1; assign v1 = 0; assign o0 = ~&({a >= v1, `D}); endmodule
module z6(input a, output [63:0] o0); wire [6:0] c = 7'h7f; wire [7:0] v1; assign v1 = !(|c[4:2]); assign o0 = ~&({a >= v1, `D}); endmodule
module z7(input a, output [63:0] o0); wire [6:0] c = 7'h7f; wire [7:0] v1; assign v1 = !(|($signed(c[4:2]))); assign o0 = ~&({a >= v1, `D}); endmodule
module z8(input a, output [63:0] o0); wire [6:0] c = 7'h7f; wire [7:0] v1; assign v1 = !(|($signed(c[4:2]))); assign o0 = ~&({a >= v1[3:0], `D}); endmodule
