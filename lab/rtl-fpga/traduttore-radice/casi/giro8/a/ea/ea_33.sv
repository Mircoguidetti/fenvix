module ea_33(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [7:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd1; r1 <= 8'd255; end
    else begin
      t = a == 8'd9;
      r0 <= {a[3:0], b};
      r0 <= en;
      r1 <= r0 + 1;
      if (a[0]) if (clr) r1 <= r1 + en;
      if (a[0]) if (clr) r0 <= r0 ^ clr;
      if (a[0]) if (en) r0 <= {a[3:0], b};
    end
endmodule
