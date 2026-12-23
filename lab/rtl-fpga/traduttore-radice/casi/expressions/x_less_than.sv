module x_less_than(input clk, output reg [3:0] a, output reg [3:0] b, output reg [3:0] c, output reg [3:0] d, output reg [3:0] e, output reg [15:0] f);
 localparam [7:0] P2 = 0;
 always @(posedge clk) begin if (((16'd0 | (6'd0 / P2)) > 4'd0)) a <= 1; else a <= 2; if (33'd0 <= ((16'd0 | (6'd0 / P2)) > 4'd0)) b <= 1; else b <= 2;
 if ((6'd0 / P2)) c <= 1; else c <= 2; if ((6'd0 / P2) > 0) d <= 1; else d <= 2; if (33'd0 <= 1'bx) e <= 1; else e <= 2; f <= 16'd1 | (6'd0/P2); end
endmodule
