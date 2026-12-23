module q(input clk, input rst, input a, input [7:0] x, output reg [7:0] r, output reg [3:0] n);
  always @(posedge clk or posedge rst) if (rst) begin r <= 8'h5a; n <= 4'd1; end
    else begin if (a) begin r <= x; n <= n + 1; end end
endmodule
