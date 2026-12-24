module ea_23(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1, output reg [0:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd0; r1 <= 4'd0; r2 <= 1'd1; end
    else begin
      t = go | b[0];
      if (a[0] && en) if (b == 4'd3 && a[1]) r2 <= r0; else r0 <= b ^ r1;
      if (en) if (t) r0 <= en ^ r2;
      if (a[0]) r0 <= r0 + 1;
    end
endmodule
