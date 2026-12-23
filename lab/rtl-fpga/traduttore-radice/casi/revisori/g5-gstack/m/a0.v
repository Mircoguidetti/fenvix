module q(input clk, input rst_n, input a, input [7:0] x, output reg [7:0] r, output reg v, output reg [3:0] n);
  always @(posedge clk or negedge rst_n) if (!rst_n) begin r <= 0; v <= 0; n <= 0; end
    else begin v <= a; if (a) begin r <= x; n <= n + 1; end end
endmodule
