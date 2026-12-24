module ea_4(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [7:0] r1, output reg [0:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd0; r1 <= 8'd1; r2 <= 1'd1; end
    else begin
      t = en & ~clr;
      if (a[0] && !t) if (en && t) r0 <= r0; else r2 <= 1'd0;
      r0 <= clr + clr;
      if (a[0]) r0 <= 8'd117;
      if (b == 4'd3) begin if (clr) r1 <= {a[3:0], b}; if (go && t) r1 <= r2 + 1; end
      if (t && !t) if (b == 4'd3) r1 <= b + a;
      if (en && !go) if (clr) r1 <= go + a;
    end
endmodule
