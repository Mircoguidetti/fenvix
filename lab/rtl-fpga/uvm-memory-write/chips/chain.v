// memories read in a chain by registers: with more FPGAs the compiler does `a`, `b` and `c` one cycle before
module chain(input clk, input rst, input we, input [3:0] at, input [31:0] d, input [1:0] sel, output reg [31:0] q, output reg [7:0] r, output [3:0] now);
  reg [3:0] a [0:15]; reg [39:0] b [0:15]; reg [7:0] c [15:0]; reg [3:0] p, n;
  wire [3:0] one = a[p]; wire [39:0] two = b[one ^ n]; wire [7:0] three = c[two[3:0] + two[35:32]];
  assign now = p + n;
  always @(posedge clk) begin
    if (rst) begin p <= 0; n <= 0; end else begin p <= p + 1 + three[0]; n <= sel == 3 ? n + 3 : n; end
    if (we) case (sel) 0: a[at] <= d[3:0]; 1: b[at] <= {d[7:0], d}; 2: c[at] <= d[7:0]; default: ; endcase
    q <= two[39:8] ^ {24'd0, three}; r <= three + r;
  end
endmodule
