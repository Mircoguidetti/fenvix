module ea_35(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [0:0] r1, output reg [3:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd1; r1 <= 1'd1; r2 <= 4'd1; end
    else begin
      t = ^a;
      if (clr) r1 <= 1'd1;
      if (en) begin if (b == 4'd3 && t) r0 <= clr ^ go; if (en && !go) r1 <= r1; end
      if (a[0]) r2 <= 4'd6;
      if (r2 == 0) if (go) begin r2 <= r2 ^ b; r1 <= r1 + 1; end
    end
endmodule
