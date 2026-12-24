module ea_16(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [0:0] r1, output reg [7:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd255; r1 <= 1'd0; r2 <= 8'd0; end
    else begin
      t = ^a;
      if (en) if (clr) r0 <= 8'd120;
      if (t) r2 <= en ^ a; else r1 <= {a[3:0], b};
      if (b == 4'd3) if (r0 == 0) begin r0 <= 8'd46; r2 <= r0 + r0; end
      if (a[0]) r0 <= clr + a;
      if (t) if (a[0]) r1 <= r0 + r1;
      r0 <= a;
    end
endmodule
