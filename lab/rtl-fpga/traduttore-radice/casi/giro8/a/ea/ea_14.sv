module ea_14(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd0; r1 <= 4'd15; end
    else begin
      t = en & ~clr;
      if (a[0]) if (b == 4'd3) r0 <= r1 + 1;
      if (t && t) r1 <= 4'd7;
      if (t) if (a[0]) r1 <= 4'd10; else r0 <= {a[3:0], b}; else if (go) begin r1 <= 4'd0; r1 <= 4'd5; end
    end
endmodule
