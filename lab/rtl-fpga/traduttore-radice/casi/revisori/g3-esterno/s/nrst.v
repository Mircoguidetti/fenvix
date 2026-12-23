module m(input clk, input nrst, input [7:0] d, input start, output [7:0] q, output busy);
reg [3:0] n; reg [7:0] s;
always @(posedge clk) if (!nrst) begin n <= 0; s <= 0; end else if (n != 0) begin n <= n - 1; s <= {s[6:0], d[0]}; end else if (start) begin n <= 8; s <= d; end
assign q = s; assign busy = n != 0;
endmodule
