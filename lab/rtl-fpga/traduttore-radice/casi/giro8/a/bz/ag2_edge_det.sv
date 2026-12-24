module ag2_edge_det(input clk, input rst, input a, input [7:0] d, input ld, output reg [7:0] q, output reg a1, output reg [3:0] n);
  reg rise;
  always @(posedge clk or posedge rst)
    if (rst) begin q <= 0; a1 <= 0; n <= 0; end
    else begin
      rise = a & ~a1; a1 <= a;
      if (rise) q <= d;
      if (ld) q <= 8'hFF;
      if (rise) n <= n + 1;
    end
endmodule
