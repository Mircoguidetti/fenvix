module h01(input clk, input signed [3:0] a, output reg signed [31:0] t, output reg signed [31:0] u, output reg [31:0] w);
  always @(posedge clk) begin t <= (a[1:0] == 0 ? 0 : a[1:0] == 1 ? 1 : a[1:0] == 2 ? -1 : 2) ** a; u <= 32'sh80000000 % (a[0] ? -1 : 2); w <= 5; if (a[1]) w <= 32'd7 / a[3:2]; if (a[2]) u <= -32'sd7 >>> a; if (a == 3) t <= -32'sd9 % a; end
endmodule
