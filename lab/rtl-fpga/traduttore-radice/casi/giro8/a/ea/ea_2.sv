module ea_2(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd255; r1 <= 4'd15; end
    else begin
      t = ^a;
      if (b == 4'd3) r1 <= en + clr;
      if (a[0] && a[1]) if (r0 == 0 && a[1]) r1 <= en; else if (clr) r0 <= b ^ en;
      if (b == 4'd3 && !t) if (go) r0 <= r0 ^ a;
    end
endmodule
