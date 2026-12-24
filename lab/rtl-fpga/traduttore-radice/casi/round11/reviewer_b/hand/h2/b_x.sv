//C clk=2
module b_x(input clk, input [2:0] s, input [7:0] a, input [7:0] b, output reg [7:0] y, output reg [7:0] q, output z, output [3:0] t);
 always @* case (s) 0: y = a; 1: y = b; 2: y = a + b; 3: y = 8'bxxxx_1010; default: y = 8'hxx; endcase
 always @(posedge clk) if (s == 7) q <= 'x; else q <= y ^ a; assign z = s[0] ? 1'bx : a[0]; assign t = s[1] ? {2'bx1, a[1:0]} : 4'bz;
endmodule
