module ea_8(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [7:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd1; r1 <= 8'd255; end
    else begin
      t = en & ~clr;
      if (b == 4'd3) if (en) r1 <= r0;
      if (b == 4'd3) if (r0 == 0) begin r0 <= r1 + 1; r0 <= clr ^ en; end
      if (go && !t) if (b == 4'd3) r0 <= a;
      if (b == 4'd3 && !a[1]) begin r1 <= en; if (en && a[1]) r0 <= r1 + 1; end
    end
endmodule
