module t(input clk, input rst_n, input [7:0] d, output reg [7:0] q, output reg v);
wire [3:0] lim = 4'd9; reg [3:0] c;
always @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; v <= 0; q <= 0; end else if (c == lim[3:0]) begin c <= 0; v <= 1; q <= d; end else begin c <= c + 1; v <= 0; end
endmodule
