module sub(input clk, input rst, input [7:0] d, output reg [7:0] r); always @(posedge clk) if (rst) r <= 8'h11; else r <= r + d; endmodule
module dev(input clk, input rst, input [7:0] d, output reg [7:0] q, output [7:0] y, output [7:0] t, output reg big);
  reg [7:0] a; reg [39:0] w; reg [0:7] rev; reg [7:0] dead; reg [3:0] fixed = 5; reg [7:0] twin1, twin2; reg [7:0] m [8:15]; reg [7:0] n [0:3]; reg [2:0] p;
  wire [7:0] s; wire [7:0] next = a + 1; sub u(clk, rst, d, s);
  genvar i; generate for (i = 0; i < 2; i = i + 1) begin : g reg [3:0] c; always @(posedge clk) if (rst) c <= 0; else c <= c + i + 1; end endgenerate
  always @(posedge clk) begin
    fixed <= 5; dead <= d; p <= rst ? 0 : p + 1; m[{1'b1, p}] <= d; n[p[1:0]] <= d ^ 8'h55;
    if (rst) begin a <= 0; w <= 0; rev <= 8'h81; twin1 <= 0; twin2 <= 0; q <= 0; big <= 0; end
    else begin a <= next; w <= {w[31:0], d}; rev <= {rev[1:7], rev[0]}; twin1 <= twin1 + d; twin2 <= twin2 + d; q <= twin1 ^ twin2 ^ m[{1'b1, p}] ^ n[p[1:0]]; big <= w > 40'h8000000000; end
  end
  assign y = a ^ {g[1].c, g[0].c} ^ rev, t = s + fixed + d;
endmodule
