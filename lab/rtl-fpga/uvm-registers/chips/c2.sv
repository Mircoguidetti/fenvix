module c2(input clk, input rst, input [31:0] key, input [15:0] e, input [7:0] d, input [1:0] a,
          output reg [7:0] z, output reg [7:0] q, output [7:0] cnt, output [7:0] lg, output [15:0] pq);
  reg [8:1] om [3:0];
  reg [7:0] r, hi, c;
  wire [7:0] n = r + 8'd1;
  assign cnt = c;
  assign lg = z ^ d;
  assign pq = e;
  always @(posedge clk) begin
    if (rst) begin r <= 0; z <= 0; hi <= 0; q <= 0; c <= 0; end
    else begin r <= d; z <= n; hi <= {4'd0, d[3:0]}; q <= hi + om[a]; c <= c + 1; end
    om[a] <= d;
  end
endmodule
