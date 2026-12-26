module x1a (input clk, input [7:0] a, output [7:0] y); localparam logic P = 1'bx; if (P) assign y = a; else assign y = ~a; endmodule
module x1b (input clk, input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'bxx; if (P) assign y = a; else assign y = ~a; endmodule
module x1c (input clk, input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'b0x; if (P) assign y = a; else assign y = ~a; endmodule
module x1d (input clk, input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'b0x; if (P == 2'b01) assign y = a; else assign y = ~a; endmodule
module x1e (input clk, input [7:0] a, output [7:0] y); localparam logic [3:0] P = 4'bzz00; if (P[2]) assign y = a; else assign y = ~a; endmodule
module x1f (input clk, input [7:0] a, output [7:0] y); localparam logic P = 1'bz; if (!P) assign y = a; else assign y = ~a; endmodule
module x1g (input clk, input [7:0] a, output [7:0] y); localparam logic P = 1'bx; localparam logic Q = P & 1'b1; if (Q) assign y = a; else assign y = ~a; endmodule
module x1h (input clk, input [7:0] a, output [7:0] y); parameter P = 'x; if (P) assign y = a; else assign y = ~a; endmodule
module x1i (input clk, input [7:0] a, output [7:0] y); localparam logic P = 1'bx; assign y = P ? a : a; localparam int W = P ? 3 : 5; if (1) begin wire [W-1:0] t = a; end endmodule
module x1j (input clk, input [7:0] a, output [7:0] y); localparam logic [1:0] P = 2'bx1; case (P) 2'b01: assign y = a; default: assign y = ~a; endcase endmodule
