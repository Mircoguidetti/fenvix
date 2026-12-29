module t(input clk1, clk2, input arst, input [3:0] sel, output reg [7:0] c1, c2, output reg [7:0] x, output o);
 wire ck = sel[0] ? clk1 : clk2; reg tog; reg [2:0] sy;
 always @(posedge clk1 or posedge arst) if (arst) c1 <= 0; else c1 <= c1 + sel;
 always @(posedge clk1 or posedge arst) if (arst) tog <= 0; else if (sel[1]) tog <= ~tog;
 always @(negedge clk2 or posedge arst) if (arst) sy <= 0; else sy <= {sy[1:0],tog}; assign o = sy[2]^sy[1];
 always @(posedge clk2 or posedge arst) if (arst) c2 <= 8'hff; else if (o) c2 <= c1; always @(posedge ck) x <= x + 1;
endmodule
