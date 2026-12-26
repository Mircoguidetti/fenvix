module t(input clk, input [7:0] a, output reg [7:0] q);
wire [3:0] sh = 4'd9; always_ff @(posedge clk) if ((8'hff >> sh) == a[0]) q <= a; else q <= a << sh;
endmodule
