module mix(input clk, input rst, input [7:0] in, input sel, input [3:0] ra, input we, output reg [7:0] q,
  output [7:0] y, output [7:0] thru, output [7:0] fromreg, output [7:0] rd, output signed [10:3] sg, output ready, output [8:0] half);
  reg [7:0] h = 8'h5a; reg [7:0] mem [0:15]; reg [2:0] c;
  initial c = 3;
  always @(posedge clk) begin
    if (rst) begin q <= 0; h <= 8'h11; end else begin q <= q + in; h <= h ^ in; end
    c <= c + 1;
    if (we) mem[ra] <= in; 
    if (we & sel) mem[ra ^ 4'd1] <= h;
  end
  assign y = sel ? h : in + q; assign thru = in; assign fromreg = h + 1; assign rd = mem[ra];
  assign sg = $signed(in) >>> c; assign ready = ~rst & (c != 5); assign half = {q, sel};
endmodule
