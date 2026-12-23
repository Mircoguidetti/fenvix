module q(input clk, input rst_n, input a, input [7:0] x, output reg [7:0] r, output reg [3:0] n);
  always @(posedge clk or negedge rst_n) if (!rst_n) begin r <= 8'h5a; n <= 4'd1; end
    else begin if (a) begin r <= x; n <= n + 1; end end
endmodule
