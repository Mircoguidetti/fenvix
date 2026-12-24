module left_side(input clk, input [2:0] i, input [1:0] j, input [15:0] d, output reg [7:0] a, output reg [7:0] b, output reg [31:0] q, output [7:0] s);
  typedef struct packed { logic [3:0] h; logic [3:0] l; } p_t; p_t [3:0] r; logic [3:0][7:0] w;
  always @(posedge clk) begin {a, b} <= d; w[j][i +: 2] <= d[1:0]; r[j].l <= d[7:4]; r[2].h[j] <= d[9]; {a[0], w[1][3:0]} <= d[12:8]; end
  always @(posedge clk) begin q[{j, 3'b0} +: 8] <= d[7:0]; {q[0], q[31]} <= d[3:2]; end
  assign s = {r[j]};
endmodule
