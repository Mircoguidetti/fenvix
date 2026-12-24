module ea_15(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [3:0] r0, output reg [0:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 4'd0; r1 <= 1'd0; end
    else begin
      t = r0 == 0;
      if (a[0]) begin if (a[0]) r1 <= go; if (r1 == 0) r0 <= 4'd0; end
      if (t && !go) begin if (en && !go) begin r1 <= go; r0 <= r1 + 1; end if (t) r1 <= r0 + 1; else r1 <= go + go; end
      r1 <= r0 + r0;
      if (r1 == 0) r1 <= r0 + 1;
      if (en) begin r1 <= a; r1 <= r1; end
      if (a[0]) if (b == 4'd3) r0 <= {a[3:0], b}; else r0 <= clr; else if (en) r0 <= {a[3:0], b};
    end
endmodule
